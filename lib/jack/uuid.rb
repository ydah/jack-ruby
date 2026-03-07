# frozen_string_literal: true

module Jack
  module UUID
    module_function

    def generate_client
      FFI::LibJack.jack_client_uuid_generate
    end

    def generate_port(port_id)
      FFI::LibJack.jack_port_uuid_generate(port_id)
    end

    def to_index(uuid)
      FFI::LibJack.jack_uuid_to_index(uuid)
    end

    def compare(left, right)
      FFI::LibJack.jack_uuid_compare(left, right)
    end

    def copy(uuid)
      pointer = ::FFI::MemoryPointer.new(:uint64)
      FFI::LibJack.jack_uuid_copy(pointer, uuid)
      pointer.read_uint64
    end

    def clear(uuid)
      pointer = ::FFI::MemoryPointer.new(:uint64)
      pointer.write_uint64(uuid)
      FFI::LibJack.jack_uuid_clear(pointer)
      pointer.read_uint64
    end

    def parse(value)
      pointer = ::FFI::MemoryPointer.new(:uint64)
      result = FFI::LibJack.jack_uuid_parse(value, pointer)
      raise Error, "Failed to parse UUID '#{value}'" unless result.zero?

      pointer.read_uint64
    end

    def unparse(uuid)
      pointer = ::FFI::MemoryPointer.new(:char, FFI::Types::JACK_UUID_STRING_SIZE)
      FFI::LibJack.jack_uuid_unparse(uuid, pointer)
      pointer.read_string
    end

    def empty?(uuid)
      FFI::LibJack.jack_uuid_empty(uuid) != 0
    end
  end
end
