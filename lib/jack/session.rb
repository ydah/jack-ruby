# frozen_string_literal: true

module Jack
  class Session
    attr_reader :client

    def initialize(client)
      @client = client
    end

    def on_session(&block)
      ffi_proc = proc { |event_ptr, _arg|
        block.call(event_ptr)
      }
      @client.callback_manager.register(:session, block, ffi_proc)
      FFI::LibJack.jack_set_session_callback(@client.handle, ffi_proc, nil)
    end

    def reply(event_ptr)
      result = FFI::LibJack.jack_session_reply(@client.handle, event_ptr)
      raise Error, "Failed to reply to session event" unless result.zero?
    end

    def uuid
      FFI::LibJack.jack_client_get_uuid(@client.handle)
    end

    def notify(target: nil, type: :save, path:)
      type_val = case type
                 when :save then 1
                 when :save_and_quit then 2
                 when :save_template then 3
                 else type
                 end

      ptr = FFI::LibJack.jack_session_notify(@client.handle, target, type_val, path)
      return [] if ptr.null?

      commands = []
      offset = 0
      cmd_size = FFI::Structs::JackSessionCommand.size
      loop do
        cmd = FFI::Structs::JackSessionCommand.new(ptr + offset)
        break if cmd[:uuid].nil?

        commands << { uuid: cmd[:uuid], name: cmd[:name], command: cmd[:command], flags: cmd[:flags] }
        offset += cmd_size
      end

      FFI::LibJack.jack_session_commands_free(ptr)
      commands
    end

    def reserve_name(name, uuid)
      result = FFI::LibJack.jack_reserve_client_name(@client.handle, name, uuid)
      raise Error, "Failed to reserve client name" unless result.zero?
    end

    def client_has_callback?(name)
      FFI::LibJack.jack_client_has_session_callback(@client.handle, name) != 0
    end
  end
end
