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
end
