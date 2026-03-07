# frozen_string_literal: true

module Jack
  class RingBuffer
    def initialize(size)
      @handle = FFI::LibJack.jack_ringbuffer_create(size)
      raise Error, "Failed to create ring buffer" if @handle.null?
    end

    def read(count)
      buf = ::FFI::MemoryPointer.new(:char, count)
      bytes_read = FFI::LibJack.jack_ringbuffer_read(@handle, buf, count)
      buf.read_string(bytes_read)
    end

    def write(data)
      ptr = ::FFI::MemoryPointer.from_string(data)
      FFI::LibJack.jack_ringbuffer_write(@handle, ptr, data.bytesize)
    end

    def peek(count)
      buf = ::FFI::MemoryPointer.new(:char, count)
      bytes_read = FFI::LibJack.jack_ringbuffer_peek(@handle, buf, count)
      buf.read_string(bytes_read)
    end

    def read_space
      FFI::LibJack.jack_ringbuffer_read_space(@handle)
    end

    def write_space
      FFI::LibJack.jack_ringbuffer_write_space(@handle)
    end

    def read_advance(count)
      FFI::LibJack.jack_ringbuffer_read_advance(@handle, count)
    end

    def write_advance(count)
      FFI::LibJack.jack_ringbuffer_write_advance(@handle, count)
    end

    def reset
      FFI::LibJack.jack_ringbuffer_reset(@handle)
    end

    def reset_size(size)
      FFI::LibJack.jack_ringbuffer_reset_size(@handle, size)
    rescue Jack::NotImplementedError
      raise Jack::NotImplementedError, "Ring buffer resizing is not available on this JACK installation"
    end

    def mlock
      result = FFI::LibJack.jack_ringbuffer_mlock(@handle)
      raise Error, "Failed to mlock ring buffer" unless result.zero?
    end

    def read_vector
      vec = ::FFI::MemoryPointer.new(FFI::Structs::RingBufferData, 2)
      FFI::LibJack.jack_ringbuffer_get_read_vector(@handle, vec)
      2.times.map do |i|
        data = FFI::Structs::RingBufferData.new(vec + (i * FFI::Structs::RingBufferData.size))
        { pointer: data[:buf], length: data[:len] }
      end
    end

    def write_vector
      vec = ::FFI::MemoryPointer.new(FFI::Structs::RingBufferData, 2)
      FFI::LibJack.jack_ringbuffer_get_write_vector(@handle, vec)
      2.times.map do |i|
        data = FFI::Structs::RingBufferData.new(vec + (i * FFI::Structs::RingBufferData.size))
        { pointer: data[:buf], length: data[:len] }
      end
    end

    def free
      return unless @handle

      FFI::LibJack.jack_ringbuffer_free(@handle)
      @handle = nil
    end
  end
end
