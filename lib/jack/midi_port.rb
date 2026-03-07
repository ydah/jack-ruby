# frozen_string_literal: true

module Jack
  class MidiPort < Port
    def event_count(nframes)
      buf = FFI::LibJack.jack_port_get_buffer(@handle, nframes)
      FFI::LibJack.jack_midi_get_event_count(buf)
    end

    def read_event(index, nframes)
      buf = FFI::LibJack.jack_port_get_buffer(@handle, nframes)
      event = FFI::Structs::JackMidiEvent.new
      result = FFI::LibJack.jack_midi_event_get(event, buf, index)
      return nil unless result.zero?

      data = event[:buffer].read_array_of_uint8(event[:size])
      Midi::Event.new(event[:time], data)
    end

    def read_all_events(nframes)
      buf = FFI::LibJack.jack_port_get_buffer(@handle, nframes)
      count = FFI::LibJack.jack_midi_get_event_count(buf)
      events = []
      event_struct = FFI::Structs::JackMidiEvent.new

      count.times do |i|
        next unless FFI::LibJack.jack_midi_event_get(event_struct, buf, i).zero?

        data = event_struct[:buffer].read_array_of_uint8(event_struct[:size])
        events << Midi::Event.new(event_struct[:time], data)
      end

      events
    end

    def clear_buffer(nframes)
      buf = FFI::LibJack.jack_port_get_buffer(@handle, nframes)
      FFI::LibJack.jack_midi_clear_buffer(buf)
    end

    def reset_buffer(nframes)
      buf = FFI::LibJack.jack_port_get_buffer(@handle, nframes)
      FFI::LibJack.jack_midi_reset_buffer(buf)
    rescue Jack::NotImplementedError
      FFI::LibJack.jack_midi_clear_buffer(buf)
    end

    def reserve_event(time, data_size, nframes)
      buf = FFI::LibJack.jack_port_get_buffer(@handle, nframes)
      FFI::LibJack.jack_midi_event_reserve(buf, time, data_size)
    end

    def write_event(time, data, nframes)
      buf = FFI::LibJack.jack_port_get_buffer(@handle, nframes)
      data_bytes = data.is_a?(Array) ? data : data.bytes
      ptr = ::FFI::MemoryPointer.new(:uint8, data_bytes.size)
      ptr.write_array_of_uint8(data_bytes)
      FFI::LibJack.jack_midi_event_write(buf, time, ptr, data_bytes.size)
    end

    def max_event_size(nframes)
      buf = FFI::LibJack.jack_port_get_buffer(@handle, nframes)
      FFI::LibJack.jack_midi_max_event_size(buf)
    end

    def lost_event_count(nframes)
      buf = FFI::LibJack.jack_port_get_buffer(@handle, nframes)
      FFI::LibJack.jack_midi_get_lost_event_count(buf)
    end
  end
end
