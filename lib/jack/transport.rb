# frozen_string_literal: true

module Jack
  class Transport
    STATES = {
      0 => :stopped,
      1 => :rolling,
      2 => :looping,
      3 => :starting
    }.freeze
    STATE_VALUES = STATES.invert.freeze

    attr_reader :client

    def initialize(client)
      @client = client
    end

    def state
      pos = FFI::Structs::JackPosition.new
      state_val = FFI::LibJack.jack_transport_query(@client.handle, pos)
      STATES[state_val] || :unknown
    end

    def query
      pos = FFI::Structs::JackPosition.new
      state_val = FFI::LibJack.jack_transport_query(@client.handle, pos)
      {
        state: STATES[state_val] || :unknown,
        frame: pos[:frame],
        frame_rate: pos[:frame_rate],
        usecs: pos[:usecs],
        valid: pos[:valid],
        bar: pos[:bar],
        beat: pos[:beat],
        tick: pos[:tick],
        bar_start_tick: pos[:bar_start_tick],
        beats_per_bar: pos[:beats_per_bar],
        beat_type: pos[:beat_type],
        ticks_per_beat: pos[:ticks_per_beat],
        beats_per_minute: pos[:beats_per_minute]
      }
    end

    def legacy_info
      info = FFI::Structs::JackTransportInfo.new
      FFI::LibJack.jack_get_transport_info(@client.handle, info)

      {
        frame_rate: info[:frame_rate],
        usecs: info[:usecs],
        valid: info[:valid],
        transport_state: STATES[info[:transport_state]] || :unknown,
        frame: info[:frame],
        loop_start: info[:loop_start],
        loop_end: info[:loop_end],
        smpte_offset: info[:smpte_offset],
        smpte_frame_rate: info[:smpte_frame_rate],
        bar: info[:bar],
        beat: info[:beat],
        tick: info[:tick],
        bar_start_tick: info[:bar_start_tick],
        beats_per_bar: info[:beats_per_bar],
        beat_type: info[:beat_type],
        ticks_per_beat: info[:ticks_per_beat],
        beats_per_minute: info[:beats_per_minute]
      }
    rescue Jack::NotImplementedError
      raise Jack::NotImplementedError, "Legacy transport info is not available on this JACK installation"
    end

    def legacy_info=(values)
      info = FFI::Structs::JackTransportInfo.new
      values.each do |key, value|
        next unless info.members.include?(key)

        info[key] = key == :transport_state && value.is_a?(Symbol) ? STATE_VALUES.fetch(value, value) : value
      end
      FFI::LibJack.jack_set_transport_info(@client.handle, info)
    rescue Jack::NotImplementedError
      raise Jack::NotImplementedError, "Legacy transport info is not available on this JACK installation"
    end

    def frame
      FFI::LibJack.jack_get_current_transport_frame(@client.handle)
    end

    def start
      FFI::LibJack.jack_transport_start(@client.handle)
    end

    def stop
      FFI::LibJack.jack_transport_stop(@client.handle)
    end

    def locate(frame_pos)
      result = FFI::LibJack.jack_transport_locate(@client.handle, frame_pos)
      raise Error, "Failed to locate transport" unless result.zero?
    end

    def reposition(position_hash)
      pos = FFI::Structs::JackPosition.new
      position_hash.each do |key, value|
        pos[key] = value if pos.members.include?(key)
      end
      result = FFI::LibJack.jack_transport_reposition(@client.handle, pos)
      raise Error, "Failed to reposition transport" unless result.zero?
    end

    def on_sync(&block)
      ffi_proc = proc { |state, pos_ptr, _arg|
        block.call(STATES[state] || :unknown, pos_ptr) ? 1 : 0
      }
      @client.callback_manager.register(:sync, block, ffi_proc)
      FFI::LibJack.jack_set_sync_callback(@client.handle, ffi_proc, nil)
    end

    def sync_timeout=(usecs)
      FFI::LibJack.jack_set_sync_timeout(@client.handle, usecs)
    end

    def set_timebase(conditional: false, &block)
      ffi_proc = proc { |state, nframes, pos_ptr, new_pos, _arg|
        block.call(STATES[state] || :unknown, nframes, pos_ptr, new_pos != 0)
      }
      @client.callback_manager.register(:timebase, block, ffi_proc)
      result = FFI::LibJack.jack_set_timebase_callback(
        @client.handle, conditional ? 1 : 0, ffi_proc, nil
      )
      raise Error, "Failed to set timebase callback" unless result.zero?
    end

    def release_timebase
      result = FFI::LibJack.jack_release_timebase(@client.handle)
      raise Error, "Failed to release timebase" unless result.zero?
    end
  end
end
