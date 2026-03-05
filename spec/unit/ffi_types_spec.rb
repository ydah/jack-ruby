# frozen_string_literal: true

RSpec.describe Jack::FFI::Types do
  describe "port flags" do
    it "defines correct values" do
      expect(Jack::FFI::Types::JackPortIsInput).to eq(0x1)
      expect(Jack::FFI::Types::JackPortIsOutput).to eq(0x2)
      expect(Jack::FFI::Types::JackPortIsPhysical).to eq(0x4)
      expect(Jack::FFI::Types::JackPortCanMonitor).to eq(0x8)
      expect(Jack::FFI::Types::JackPortIsTerminal).to eq(0x10)
    end
  end

  describe "options flags" do
    it "defines correct values" do
      expect(Jack::FFI::Types::JackNullOption).to eq(0x00)
      expect(Jack::FFI::Types::JackNoStartServer).to eq(0x01)
      expect(Jack::FFI::Types::JackUseExactName).to eq(0x02)
      expect(Jack::FFI::Types::JackServerName).to eq(0x04)
    end
  end

  describe "status flags" do
    it "defines correct values" do
      expect(Jack::FFI::Types::JackFailure).to eq(0x01)
      expect(Jack::FFI::Types::JackServerFailed).to eq(0x10)
      expect(Jack::FFI::Types::JackClientZombie).to eq(0x1000)
    end
  end

  describe "port type constants" do
    it "defines audio and midi types" do
      expect(Jack::FFI::Types::JACK_DEFAULT_AUDIO_TYPE).to eq("32 bit float mono audio")
      expect(Jack::FFI::Types::JACK_DEFAULT_MIDI_TYPE).to eq("8 bit raw midi")
    end
  end

  describe "position bits" do
    it "defines correct values" do
      expect(Jack::FFI::Types::JackPositionBBT).to eq(0x10)
      expect(Jack::FFI::Types::JackPositionTimecode).to eq(0x20)
      expect(Jack::FFI::Types::JackBBTFrameOffset).to eq(0x40)
    end
  end

  describe "session flags" do
    it "defines correct values" do
      expect(Jack::FFI::Types::JackSessionSaveError).to eq(0x01)
      expect(Jack::FFI::Types::JackSessionNeedTerminal).to eq(0x02)
    end
  end
end
