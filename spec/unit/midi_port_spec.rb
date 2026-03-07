# frozen_string_literal: true

RSpec.describe Jack::MidiPort do
  let(:port_handle) { FFI::Pointer.new(0xCAFEBABE) }
  let(:buffer_handle) { FFI::Pointer.new(0xBEEFCAFE) }
  let(:client) { instance_double(Jack::Client, handle: FFI::Pointer.new(0xDEADBEEF)) }

  subject(:port) { described_class.new(port_handle, client) }

  before do
    allow(Jack::FFI::LibJack).to receive(:jack_port_get_buffer).and_return(buffer_handle)
  end

  describe "#reset_buffer" do
    it "uses jack_midi_reset_buffer when available" do
      allow(Jack::FFI::LibJack).to receive(:jack_midi_reset_buffer)

      port.reset_buffer(128)

      expect(Jack::FFI::LibJack).to have_received(:jack_midi_reset_buffer).with(buffer_handle)
    end

    it "falls back to jack_midi_clear_buffer when reset is unavailable" do
      allow(Jack::FFI::LibJack).to receive(:jack_midi_reset_buffer).and_raise(Jack::NotImplementedError)
      allow(Jack::FFI::LibJack).to receive(:jack_midi_clear_buffer)

      port.reset_buffer(128)

      expect(Jack::FFI::LibJack).to have_received(:jack_midi_clear_buffer).with(buffer_handle)
    end
  end
end
