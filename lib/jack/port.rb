# frozen_string_literal: true

module Jack
  class Port
    attr_reader :handle, :client

    def initialize(handle, client)
      @handle = handle
      @client = client
    end

    def name
      FFI::LibJack.jack_port_name(@handle)
    end

    def short_name
      FFI::LibJack.jack_port_short_name(@handle)
    end

    def full_name
      name
    end

    def type
      FFI::LibJack.jack_port_type(@handle)
    end

    def flags
      FFI::LibJack.jack_port_flags(@handle)
    end

    def uuid
      FFI::LibJack.jack_port_uuid(@handle)
    end

    def input?
      (flags & FFI::Types::JackPortIsInput) != 0
    end

    def output?
      (flags & FFI::Types::JackPortIsOutput) != 0
    end

    def physical?
      (flags & FFI::Types::JackPortIsPhysical) != 0
    end

    def mine?
      FFI::LibJack.jack_port_is_mine(@client.handle, @handle) != 0
    end

    def connections
      ptr = FFI::LibJack.jack_port_get_connections(@handle)
      return [] if ptr.null?

      result = read_string_array(ptr)
      FFI::LibJack.jack_free(ptr)
      result
    end

    def connected_to?(port_name)
      FFI::LibJack.jack_port_connected_to(@handle, port_name) != 0
    end

    def connected_count
      FFI::LibJack.jack_port_connected(@handle)
    end

    def tie(other_port)
      result = FFI::LibJack.jack_port_tie(@handle, other_port.handle)
      raise Error, "Failed to tie port" unless result.zero?
    rescue Jack::NotImplementedError
      raise Jack::NotImplementedError, "Port tying is not available on this JACK installation"
    end

    def untie
      result = FFI::LibJack.jack_port_untie(@handle)
      raise Error, "Failed to untie port" unless result.zero?
    rescue Jack::NotImplementedError
      raise Jack::NotImplementedError, "Port untying is not available on this JACK installation"
    end

    def rename(new_name)
      result = begin
        FFI::LibJack.jack_port_rename(@client.handle, @handle, new_name)
      rescue Jack::NotImplementedError
        FFI::LibJack.jack_port_set_name(@handle, new_name)
      end

      raise Error, "Failed to rename port" unless result.zero?

      new_name
    rescue Jack::NotImplementedError
      raise Jack::NotImplementedError, "Port rename is not available on this JACK installation"
    end

    def aliases
      ptr1 = ::FFI::MemoryPointer.new(:pointer, 2)
      buf1 = ::FFI::MemoryPointer.new(:char, FFI::LibJack.jack_port_name_size)
      buf2 = ::FFI::MemoryPointer.new(:char, FFI::LibJack.jack_port_name_size)
      ptr1.put_pointer(0, buf1)
      ptr1.put_pointer(::FFI::Pointer.size, buf2)

      count = FFI::LibJack.jack_port_get_aliases(@handle, ptr1)
      result = []
      result << buf1.read_string if count >= 1
      result << buf2.read_string if count >= 2
      result
    end

    def set_alias(alias_name)
      result = FFI::LibJack.jack_port_set_alias(@handle, alias_name)
      raise Error, "Failed to set alias" unless result.zero?
    end

    def unset_alias(alias_name)
      result = FFI::LibJack.jack_port_unset_alias(@handle, alias_name)
      raise Error, "Failed to unset alias" unless result.zero?
    end

    def capture_latency_range
      range = FFI::Structs::JackLatencyRange.new
      FFI::LibJack.jack_port_get_latency_range(@handle, 0, range)
      { min: range[:min], max: range[:max] }
    end

    def playback_latency_range
      range = FFI::Structs::JackLatencyRange.new
      FFI::LibJack.jack_port_get_latency_range(@handle, 1, range)
      { min: range[:min], max: range[:max] }
    end

    def set_capture_latency_range(min:, max:)
      range = FFI::Structs::JackLatencyRange.new
      range[:min] = min
      range[:max] = max
      FFI::LibJack.jack_port_set_latency_range(@handle, 0, range)
    end

    def latency
      FFI::LibJack.jack_port_get_latency(@handle)
    rescue Jack::NotImplementedError
      raise Jack::NotImplementedError, "Legacy port latency is not available on this JACK installation"
    end

    def latency=(nframes)
      FFI::LibJack.jack_port_set_latency(@handle, nframes)
    rescue Jack::NotImplementedError
      raise Jack::NotImplementedError, "Legacy port latency is not available on this JACK installation"
    end

    def total_latency
      FFI::LibJack.jack_port_get_total_latency(@client.handle, @handle)
    rescue Jack::NotImplementedError
      raise Jack::NotImplementedError, "Legacy total port latency is not available on this JACK installation"
    end

    def recompute_total_latency
      result = FFI::LibJack.jack_recompute_total_latency(@client.handle, @handle)
      raise Error, "Failed to recompute port latency" unless result.zero?
    rescue Jack::NotImplementedError
      raise Jack::NotImplementedError, "Legacy total port latency recomputation is not available on this JACK installation"
    end

    def set_playback_latency_range(min:, max:)
      range = FFI::Structs::JackLatencyRange.new
      range[:min] = min
      range[:max] = max
      FFI::LibJack.jack_port_set_latency_range(@handle, 1, range)
    end

    def request_monitor(enabled)
      FFI::LibJack.jack_port_request_monitor(@handle, enabled ? 1 : 0)
    end

    def monitoring_input?
      FFI::LibJack.jack_port_monitoring_input(@handle) != 0
    end

    def unregister
      result = FFI::LibJack.jack_port_unregister(@client.handle, @handle)
      raise Error, "Failed to unregister port" unless result.zero?
    end

    private

    def read_string_array(ptr)
      result = []
      offset = 0
      loop do
        str_ptr = ptr.get_pointer(offset)
        break if str_ptr.null?

        result << str_ptr.read_string
        offset += ::FFI::Pointer.size
      end
      result
    end
  end
end
