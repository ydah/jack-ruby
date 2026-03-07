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

  describe "#legacy_info" do
    it "returns the legacy transport info hash" do
      allow(Jack::FFI::LibJack).to receive(:jack_get_transport_info) do |_handle, info|
        info[:frame_rate] = 48_000
        info[:transport_state] = 1
        info[:frame] = 512
        info[:beats_per_minute] = 120.0
      end

      expect(transport.legacy_info).to include(
        frame_rate: 48_000,
        transport_state: :rolling,
        frame: 512,
        beats_per_minute: 120.0
      )
    end

    it "raises a clear error when the legacy API is unavailable" do
      allow(Jack::FFI::LibJack).to receive(:jack_get_transport_info).and_raise(Jack::NotImplementedError)

      expect { transport.legacy_info }.to raise_error(Jack::NotImplementedError, /Legacy transport info/)
    end
  end

  describe "#legacy_info=" do
    it "writes the legacy transport info struct" do
      allow(Jack::FFI::LibJack).to receive(:jack_set_transport_info)

      transport.legacy_info = { transport_state: :rolling, frame: 1024, beats_per_minute: 90.0 }

      expect(Jack::FFI::LibJack).to have_received(:jack_set_transport_info) do |_handle, info|
        expect(info[:transport_state]).to eq(1)
        expect(info[:frame]).to eq(1024)
        expect(info[:beats_per_minute]).to eq(90.0)
      end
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
