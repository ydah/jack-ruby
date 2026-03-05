# frozen_string_literal: true

RSpec.describe Jack::Transport do
  let(:fake_handle) { FFI::Pointer.new(0xDEADBEEF) }
  let(:client) do
    instance_double(Jack::Client, handle: fake_handle, callback_manager: Jack::CallbackManager.new)
  end

  subject(:transport) { described_class.new(client) }

  describe "#state" do
    it "returns :stopped" do
      allow(Jack::FFI::LibJack).to receive(:jack_transport_query) do |_handle, pos|
        pos[:frame] = 0
        pos[:frame_rate] = 48_000
        0
      end
      expect(transport.state).to eq(:stopped)
    end

    it "returns :rolling" do
      allow(Jack::FFI::LibJack).to receive(:jack_transport_query) do |_handle, pos|
        pos[:frame] = 100
        1
      end
      expect(transport.state).to eq(:rolling)
    end
  end

  describe "#query" do
    it "returns position hash" do
      allow(Jack::FFI::LibJack).to receive(:jack_transport_query) do |_handle, pos|
        pos[:frame] = 44_100
        pos[:frame_rate] = 44_100
        1
      end
      result = transport.query
      expect(result[:state]).to eq(:rolling)
      expect(result[:frame]).to eq(44_100)
      expect(result[:frame_rate]).to eq(44_100)
    end
  end

  describe "#frame" do
    it "returns current frame" do
      allow(Jack::FFI::LibJack).to receive(:jack_get_current_transport_frame).and_return(96_000)
      expect(transport.frame).to eq(96_000)
    end
  end

  describe "#start / #stop" do
    it "starts transport" do
      allow(Jack::FFI::LibJack).to receive(:jack_transport_start)
      transport.start
      expect(Jack::FFI::LibJack).to have_received(:jack_transport_start)
    end

    it "stops transport" do
      allow(Jack::FFI::LibJack).to receive(:jack_transport_stop)
      transport.stop
      expect(Jack::FFI::LibJack).to have_received(:jack_transport_stop)
    end
  end

  describe "#locate" do
    it "locates to frame" do
      allow(Jack::FFI::LibJack).to receive(:jack_transport_locate).and_return(0)
      expect { transport.locate(0) }.not_to raise_error
    end

    it "raises on failure" do
      allow(Jack::FFI::LibJack).to receive(:jack_transport_locate).and_return(-1)
      expect { transport.locate(0) }.to raise_error(Jack::Error)
    end
  end
end
