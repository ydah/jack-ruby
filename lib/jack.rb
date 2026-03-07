# frozen_string_literal: true

require "ffi"

require_relative "jack/version"
require_relative "jack/error"
require_relative "jack/ffi/types"
require_relative "jack/ffi/structs"
require_relative "jack/ffi/lib_jack"
require_relative "jack/callback_manager"
require_relative "jack/port"
require_relative "jack/audio_port"
require_relative "jack/midi/event"
require_relative "jack/midi_port"
require_relative "jack/transport"
require_relative "jack/session"
require_relative "jack/ring_buffer"
require_relative "jack/metadata"
require_relative "jack/uuid"
require_relative "jack/client"

module Jack
  # Re-export commonly used constants for convenience
  JackPortIsInput    = FFI::Types::JackPortIsInput
  JackPortIsOutput   = FFI::Types::JackPortIsOutput
  JackPortIsPhysical = FFI::Types::JackPortIsPhysical
  JackPortCanMonitor = FFI::Types::JackPortCanMonitor
  JackPortIsTerminal = FFI::Types::JackPortIsTerminal

  JACK_DEFAULT_AUDIO_TYPE = FFI::Types::JACK_DEFAULT_AUDIO_TYPE
  JACK_DEFAULT_MIDI_TYPE  = FFI::Types::JACK_DEFAULT_MIDI_TYPE

  class << self
    def version
      pointers = Array.new(4) { ::FFI::MemoryPointer.new(:int) }
      FFI::LibJack.jack_get_version(*pointers)

      {
        major: pointers[0].read_int,
        minor: pointers[1].read_int,
        micro: pointers[2].read_int,
        protocol: pointers[3].read_int
      }
    end

    def version_string
      FFI::LibJack.jack_get_version_string
    end

    def client_pid(name)
      FFI::LibJack.jack_get_client_pid(name)
    end

    def on_error(&block)
      @error_callback = block && proc { |message| block.call(message) }
      FFI::LibJack.jack_set_error_function(@error_callback)
    end

    def on_info(&block)
      @info_callback = block && proc { |message| block.call(message) }
      FFI::LibJack.jack_set_info_function(@info_callback)
    end
  end
end
