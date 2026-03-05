# frozen_string_literal: true

RSpec.describe Jack do
  it "has a version number" do
    expect(Jack::VERSION).not_to be_nil
  end

  it "re-exports port flag constants" do
    expect(Jack::JackPortIsInput).to eq(0x1)
    expect(Jack::JackPortIsOutput).to eq(0x2)
    expect(Jack::JackPortIsPhysical).to eq(0x4)
  end

  it "re-exports port type constants" do
    expect(Jack::JACK_DEFAULT_AUDIO_TYPE).to eq("32 bit float mono audio")
    expect(Jack::JACK_DEFAULT_MIDI_TYPE).to eq("8 bit raw midi")
  end
end
