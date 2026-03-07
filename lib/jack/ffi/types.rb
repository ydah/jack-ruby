# frozen_string_literal: true

module Jack
  module FFI
    module Types
      TYPEDEFS = {
        jack_nframes_t: :uint32,
        jack_time_t: :uint64,
        jack_uuid_t: :uint64,
        jack_client_t: :pointer,
        jack_port_t: :pointer,
        jack_intclient_t: :uint64,
        jack_midi_data_t: :uchar,
        jack_default_audio_sample_t: :float
      }.freeze

      LATENCY_CALLBACK_MODE = [
        :JackCaptureLatency, 0,
        :JackPlaybackLatency, 1
      ].freeze

      TRANSPORT_STATE = [
        :JackTransportStopped, 0,
        :JackTransportRolling, 1,
        :JackTransportLooping, 2,
        :JackTransportStarting, 3
      ].freeze

      SESSION_EVENT_TYPE = [
        :JackSessionSave, 1,
        :JackSessionSaveAndQuit, 2,
        :JackSessionSaveTemplate, 3
      ].freeze

      CALLBACKS = {
        JackProcessCallback: [[:jack_nframes_t, :pointer], :int],
        JackShutdownCallback: [[:pointer], :void],
        JackInfoShutdownCallback: [[:int, :string, :pointer], :void],
        JackSampleRateCallback: [[:jack_nframes_t, :pointer], :int],
        JackBufferSizeCallback: [[:jack_nframes_t, :pointer], :int],
        JackXRunCallback: [[:pointer], :int],
        JackPortRegistrationCallback: [[:uint32, :int, :pointer], :void],
        JackClientRegistrationCallback: [[:string, :int, :pointer], :void],
        JackPortConnectCallback: [[:uint32, :uint32, :int, :pointer], :void],
        JackPortRenameCallback: [[:uint32, :string, :string, :pointer], :int],
        JackFreewheelCallback: [[:int, :pointer], :void],
        JackGraphOrderCallback: [[:pointer], :int],
        JackThreadInitCallback: [[:pointer], :void],
        JackLatencyCallback: [[:jack_latency_callback_mode_t, :pointer], :void],
        JackThreadCallback: [[:pointer], :pointer],
        JackSyncCallback: [[:jack_transport_state_t, :pointer, :pointer], :int],
        JackTimebaseCallback: [[:jack_transport_state_t, :jack_nframes_t, :pointer, :int, :pointer], :void],
        JackSessionCallback: [[:pointer, :pointer], :void],
        JackPropertyChangeCallback: [[:jack_uuid_t, :string, :int, :pointer], :void],
        JackMessageCallback: [[:string], :void]
      }.freeze

      def self.apply_to(target)
        TYPEDEFS.each do |name, native_type|
          target.typedef(native_type, name)
        end

        target.enum(:jack_latency_callback_mode_t, LATENCY_CALLBACK_MODE)
        target.enum(:jack_transport_state_t, TRANSPORT_STATE)
        target.enum(:jack_session_event_type_t, SESSION_EVENT_TYPE)

        CALLBACKS.each do |name, (params, return_type)|
          target.callback(name, params, return_type)
        end
      end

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

      # jack_position_bits_t
      JackPositionBBT       = 0x10
      JackPositionTimecode  = 0x20
      JackBBTFrameOffset    = 0x40
      JackAudioVideoRatio   = 0x80
      JackVideoFrameOffset  = 0x100
      JackTickDouble        = 0x200

      # jack_session_flags_t
      JackSessionSaveError    = 0x01
      JackSessionNeedTerminal = 0x02

      # Port type constants
      JACK_DEFAULT_AUDIO_TYPE = "32 bit float mono audio"
      JACK_DEFAULT_MIDI_TYPE  = "8 bit raw midi"
    end
  end
end
