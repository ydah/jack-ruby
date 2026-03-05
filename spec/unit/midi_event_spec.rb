# frozen_string_literal: true

RSpec.describe Jack::Midi::Event do
  describe "Note On" do
    subject(:event) { described_class.new(0, [0x90, 60, 100]) }

    it "detects note on" do
      expect(event).to be_note_on
      expect(event).not_to be_note_off
    end

    it "returns correct channel, note, velocity" do
      expect(event.channel).to eq(0)
      expect(event.note).to eq(60)
      expect(event.velocity).to eq(100)
    end
  end

  describe "Note On with velocity 0 (Note Off)" do
    subject(:event) { described_class.new(0, [0x90, 60, 0]) }

    it "detects as note off" do
      expect(event).to be_note_off
      expect(event).not_to be_note_on
    end
  end

  describe "Note Off" do
    subject(:event) { described_class.new(0, [0x80, 60, 64]) }

    it "detects note off" do
      expect(event).to be_note_off
      expect(event).not_to be_note_on
    end

    it "returns correct channel" do
      expect(event.channel).to eq(0)
    end
  end

  describe "Note On channel 5" do
    subject(:event) { described_class.new(0, [0x95, 72, 127]) }

    it "returns correct channel" do
      expect(event.channel).to eq(5)
    end
  end

  describe "Control Change" do
    subject(:event) { described_class.new(0, [0xB0, 7, 100]) }

    it "detects CC" do
      expect(event).to be_control_change
    end

    it "returns correct controller and value" do
      expect(event.controller).to eq(7)
      expect(event.cc_value).to eq(100)
    end
  end

  describe "Program Change" do
    subject(:event) { described_class.new(0, [0xC0, 42]) }

    it "detects program change" do
      expect(event).to be_program_change
    end
  end

  describe "Pitch Bend" do
    subject(:event) { described_class.new(0, [0xE0, 0, 64]) }

    it "detects pitch bend" do
      expect(event).to be_pitch_bend
    end

    it "returns center value (0)" do
      expect(event.pitch_bend_value).to eq(0)
    end
  end

  describe "Pitch Bend max" do
    subject(:event) { described_class.new(0, [0xE0, 0x7F, 0x7F]) }

    it "returns max value" do
      expect(event.pitch_bend_value).to eq(8191)
    end
  end

  describe "Aftertouch" do
    subject(:event) { described_class.new(0, [0xA0, 60, 80]) }

    it "detects aftertouch" do
      expect(event).to be_aftertouch
    end
  end

  describe "Channel Pressure" do
    subject(:event) { described_class.new(0, [0xD0, 100]) }

    it "detects channel pressure" do
      expect(event).to be_channel_pressure
    end
  end

  describe "SysEx" do
    subject(:event) { described_class.new(0, [0xF0, 0x7E, 0x7F, 0x09, 0x01, 0xF7]) }

    it "detects sysex" do
      expect(event).to be_sysex
    end

    it "returns nil channel" do
      expect(event.channel).to be_nil
    end
  end

  describe "#to_bytes" do
    it "returns a copy of data" do
      event = described_class.new(0, [0x90, 60, 100])
      bytes = event.to_bytes
      expect(bytes).to eq([0x90, 60, 100])
      expect(bytes).not_to equal(event.data)
    end
  end

  describe "#time" do
    it "returns the frame offset" do
      event = described_class.new(42, [0x90, 60, 100])
      expect(event.time).to eq(42)
    end
  end
end
