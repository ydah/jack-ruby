# frozen_string_literal: true

RSpec.describe Jack do
  describe Jack::FFI::LibJack do
    describe ".ensure_loaded!" do
      around do |example|
        original_loaded = described_class.instance_variable_get(:@library_loaded)
        original_error = described_class.instance_variable_get(:@load_error)
        described_class.instance_variable_set(:@library_loaded, false)
        described_class.instance_variable_set(:@load_error, Jack::Error.new("libjack not found"))
        example.run
      ensure
        described_class.instance_variable_set(:@library_loaded, original_loaded)
        described_class.instance_variable_set(:@load_error, original_error)
      end

      it "raises the stored load error" do
        expect { described_class.ensure_loaded! }.to raise_error(Jack::Error, /libjack not found/)
      end
    end
  end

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

  describe ".version" do
    it "returns parsed JACK version fields" do
      allow(Jack::FFI::LibJack).to receive(:jack_get_version) do |major, minor, micro, protocol|
        major.write_int(1)
        minor.write_int(9)
        micro.write_int(22)
        protocol.write_int(3)
      end

      expect(Jack.version).to eq(major: 1, minor: 9, micro: 22, protocol: 3)
    end
  end

  describe ".version_string" do
    it "returns the JACK version string" do
      allow(Jack::FFI::LibJack).to receive(:jack_get_version_string).and_return("1.9.22")

      expect(Jack.version_string).to eq("1.9.22")
    end
  end

  describe ".client_pid" do
    it "returns the client pid for a given name" do
      allow(Jack::FFI::LibJack).to receive(:jack_get_client_pid).with("system").and_return(1234)

      expect(Jack.client_pid("system")).to eq(1234)
    end
  end

  describe ".on_error" do
    it "registers an error callback" do
      registered_callback = nil
      allow(Jack::FFI::LibJack).to receive(:jack_set_error_function) do |callback|
        registered_callback = callback
      end
      messages = []

      Jack.on_error { |message| messages << message }

      registered_callback.call("boom")

      expect(Jack::FFI::LibJack).to have_received(:jack_set_error_function).with(kind_of(Proc))
      expect(messages).to eq(["boom"])
    end

    it "restores the default callback when no block is given" do
      allow(Jack::FFI::LibJack).to receive(:jack_set_error_function)

      Jack.on_error

      expect(Jack::FFI::LibJack).to have_received(:jack_set_error_function).with(nil)
    end
  end

  describe ".on_info" do
    it "registers an info callback" do
      registered_callback = nil
      allow(Jack::FFI::LibJack).to receive(:jack_set_info_function) do |callback|
        registered_callback = callback
      end
      messages = []

      Jack.on_info { |message| messages << message }

      registered_callback.call("ready")
      expect(Jack::FFI::LibJack).to have_received(:jack_set_info_function).with(kind_of(Proc))
      expect(messages).to eq(["ready"])
    end
  end
end
