# frozen_string_literal: true

module Jack
  class Transport
    STATES = {
      0 => :stopped,
      1 => :rolling,
      2 => :looping,
      3 => :starting
    }.freeze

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
