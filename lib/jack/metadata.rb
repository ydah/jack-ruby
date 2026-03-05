# frozen_string_literal: true

module Jack
  class Metadata
    attr_reader :client

    def initialize(client)
      @client = client
    end

    def set_property(subject, key, value, type = "")
      result = FFI::LibJack.jack_set_property(@client.handle, subject, key, value, type)
      raise Error, "Failed to set property" unless result.zero?
    end

    def get_property(subject, key)
      value_ptr = ::FFI::MemoryPointer.new(:pointer)
      type_ptr = ::FFI::MemoryPointer.new(:pointer)
      result = FFI::LibJack.jack_get_property(subject, key, value_ptr, type_ptr)
      return nil unless result.zero?

      value = value_ptr.read_pointer.read_string
      type = type_ptr.read_pointer.read_string
      { value: value, type: type }
    end

    def remove_property(subject, key)
      result = FFI::LibJack.jack_remove_property(@client.handle, subject, key)
      raise Error, "Failed to remove property" unless result.zero?
    end

    def remove_properties(subject)
      result = FFI::LibJack.jack_remove_properties(@client.handle, subject)
      raise Error, "Failed to remove properties" unless result.zero?
    end

    def remove_all_properties
      result = FFI::LibJack.jack_remove_all_properties(@client.handle)
      raise Error, "Failed to remove all properties" unless result.zero?
    end

    def on_property_change(&block)
      ffi_proc = proc { |subject, key, change, _arg|
        block.call(subject, key, change)
      }
      @client.callback_manager.register(:property_change, block, ffi_proc)
      FFI::LibJack.jack_set_property_change_callback(@client.handle, ffi_proc, nil)
    end
  end
end
