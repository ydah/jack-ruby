# frozen_string_literal: true

module Jack
  module FFI
    module Types
      extend ::FFI::Library

      typedef :uint32, :jack_nframes_t
      typedef :uint64, :jack_time_t
      typedef :uint64, :jack_uuid_t
      typedef :pointer, :jack_client_t
      typedef :pointer, :jack_port_t
      typedef :uint64, :jack_intclient_t
      typedef :uchar, :jack_midi_data_t
      typedef :float, :jack_default_audio_sample_t

      JACK_UUID_SIZE = 36
      JACK_UUID_STRING_SIZE = JACK_UUID_SIZE + 1

      # jack_options_t (bit flags)
      JackNullOption    = 0x00
      JackNoStartServer = 0x01
      JackUseExactName  = 0x02
      JackServerName    = 0x04
      JackLoadName      = 0x08
      JackLoadInit      = 0x10
      JackSessionID     = 0x20

      # jack_status_t (bit flags)
      JackFailure       = 0x01
      JackInvalidOption = 0x02
      JackNameNotUnique = 0x04
      JackServerStarted = 0x08
      JackServerFailed  = 0x10
      JackServerError   = 0x20
      JackNoSuchClient  = 0x40
      JackLoadFailure   = 0x80
      JackInitFailure   = 0x100
      JackShmFailure    = 0x200
      JackVersionError  = 0x400
      JackBackendError  = 0x800
      JackClientZombie  = 0x1000

      # JackPortFlags
      JackPortIsInput    = 0x1
      JackPortIsOutput   = 0x2
      JackPortIsPhysical = 0x4
      JackPortCanMonitor = 0x8
      JackPortIsTerminal = 0x10

      # jack_latency_callback_mode_t
      enum :jack_latency_callback_mode_t, [
        :JackCaptureLatency, 0,
        :JackPlaybackLatency, 1
      ]

      # jack_transport_state_t
      enum :jack_transport_state_t, [
        :JackTransportStopped,  0,
        :JackTransportRolling,  1,
        :JackTransportLooping,  2,
        :JackTransportStarting, 3
      ]

      # jack_position_bits_t
      JackPositionBBT       = 0x10
      JackPositionTimecode  = 0x20
      JackBBTFrameOffset    = 0x40
      JackAudioVideoRatio   = 0x80
      JackVideoFrameOffset  = 0x100
      JackTickDouble        = 0x200

      # jack_session_event_type_t
      enum :jack_session_event_type_t, [
        :JackSessionSave,         1,
        :JackSessionSaveAndQuit,  2,
        :JackSessionSaveTemplate, 3
      ]

      # jack_session_flags_t
      JackSessionSaveError    = 0x01
      JackSessionNeedTerminal = 0x02

      # Port type constants
      JACK_DEFAULT_AUDIO_TYPE = "32 bit float mono audio"
      JACK_DEFAULT_MIDI_TYPE  = "8 bit raw midi"

      # Callback function types
      callback :JackProcessCallback, [:jack_nframes_t, :pointer], :int
      callback :JackShutdownCallback, [:pointer], :void
      callback :JackInfoShutdownCallback, [:int, :string, :pointer], :void
      callback :JackSampleRateCallback, [:jack_nframes_t, :pointer], :int
      callback :JackBufferSizeCallback, [:jack_nframes_t, :pointer], :int
      callback :JackXRunCallback, [:pointer], :int
      callback :JackPortRegistrationCallback, [:uint32, :int, :pointer], :void
      callback :JackClientRegistrationCallback, [:string, :int, :pointer], :void
      callback :JackPortConnectCallback, [:uint32, :uint32, :int, :pointer], :void
      callback :JackPortRenameCallback, [:uint32, :string, :string, :pointer], :int
      callback :JackFreewheelCallback, [:int, :pointer], :void
      callback :JackGraphOrderCallback, [:pointer], :int
      callback :JackThreadInitCallback, [:pointer], :void
      callback :JackLatencyCallback, [:jack_latency_callback_mode_t, :pointer], :void
      callback :JackThreadCallback, [:pointer], :pointer
      callback :JackSyncCallback, [:jack_transport_state_t, :pointer, :pointer], :int
      callback :JackTimebaseCallback, [:jack_transport_state_t, :jack_nframes_t, :pointer, :int, :pointer], :void
      callback :JackSessionCallback, [:pointer, :pointer], :void
      callback :JackPropertyChangeCallback, [:jack_uuid_t, :string, :int, :pointer], :void
      callback :JackMessageCallback, [:string], :void
    end
  end
end
