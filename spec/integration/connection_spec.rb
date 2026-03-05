# frozen_string_literal: true

RSpec.describe "JACK Integration", skip: !ENV["JACK_TEST"] do
  it "connects to JACK and creates ports" do
    Jack::Client.open("rspec_test") do |client|
      input = client.register_audio_input("in")
      output = client.register_audio_output("out")

      expect(input).to be_input
      expect(output).to be_output

      client.activate

      ports = client.get_ports(type: Jack::JACK_DEFAULT_AUDIO_TYPE)
      expect(ports).to include("rspec_test:in")
      expect(ports).to include("rspec_test:out")
    end
  end

  it "creates MIDI ports" do
    Jack::Client.open("rspec_midi") do |client|
      midi_in = client.register_midi_input("in")
      midi_out = client.register_midi_output("out")

      expect(midi_in).to be_a(Jack::MidiPort)
      expect(midi_out).to be_a(Jack::MidiPort)

      client.activate

      ports = client.get_ports(type: Jack::JACK_DEFAULT_MIDI_TYPE)
      expect(ports).to include("rspec_midi:in")
      expect(ports).to include("rspec_midi:out")
    end
  end

  it "queries transport state" do
    Jack::Client.open("rspec_transport") do |client|
      client.activate
      transport = client.transport

      state = transport.state
      expect(%i[stopped rolling starting]).to include(state)
    end
  end
end
