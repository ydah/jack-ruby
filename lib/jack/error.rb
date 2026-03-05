# frozen_string_literal: true

module Jack
  class Error < StandardError; end

  class ServerNotRunning < Error; end

  class ClientOpenFailed < Error
    attr_reader :status

    def initialize(status)
      @status = status
      super(decode_status(status))
    end

    private

    def decode_status(status)
      messages = []
      messages << "Failure" if (status & FFI::Types::JackFailure) != 0
      messages << "Invalid option" if (status & FFI::Types::JackInvalidOption) != 0
      messages << "Name not unique" if (status & FFI::Types::JackNameNotUnique) != 0
      messages << "Server started" if (status & FFI::Types::JackServerStarted) != 0
      messages << "Server failed" if (status & FFI::Types::JackServerFailed) != 0
      messages << "Server error" if (status & FFI::Types::JackServerError) != 0
      messages << "No such client" if (status & FFI::Types::JackNoSuchClient) != 0
      messages << "Load failure" if (status & FFI::Types::JackLoadFailure) != 0
      messages << "Init failure" if (status & FFI::Types::JackInitFailure) != 0
      messages << "SHM failure" if (status & FFI::Types::JackShmFailure) != 0
      messages << "Version error" if (status & FFI::Types::JackVersionError) != 0
      messages << "Backend error" if (status & FFI::Types::JackBackendError) != 0
      messages << "Client zombie" if (status & FFI::Types::JackClientZombie) != 0
      "Failed to open JACK client: #{messages.join(", ")} (status: 0x#{status.to_s(16)})"
    end
  end

  class PortRegistrationFailed < Error; end
  class ConnectionFailed < Error; end
  class InvalidOperation < Error; end
  class NotImplementedError < Error; end
end
