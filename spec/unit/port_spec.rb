# frozen_string_literal: true

RSpec.describe Jack::Port do
  let(:fake_handle) { FFI::Pointer.new(0xCAFEBABE) }
  let(:fake_client_handle) { FFI::Pointer.new(0xDEADBEEF) }
  let(:client) { instance_double(Jack::Client, handle: fake_client_handle) }

  subject(:port) { described_class.new(fake_handle, client) }

  before do
    allow(Jack::FFI::LibJack).to receive(:jack_port_name).and_return("test:in")
    allow(Jack::FFI::LibJack).to receive(:jack_port_short_name).and_return("in")
    allow(Jack::FFI::LibJack).to receive(:jack_port_type).and_return("32 bit float mono audio")
    allow(Jack::FFI::LibJack).to receive(:jack_port_flags).and_return(Jack::FFI::Types::JackPortIsInput)
    allow(Jack::FFI::LibJack).to receive(:jack_port_uuid).and_return(12_345)
  end

  describe "#name" do
    it "returns full port name" do
      expect(port.name).to eq("test:in")
    end
  end

  describe "#short_name" do
    it "returns short port name" do
      expect(port.short_name).to eq("in")
    end
  end

  describe "#type" do
    it "returns port type string" do
      expect(port.type).to eq("32 bit float mono audio")
    end
  end

  describe "#input?" do
    it "returns true for input port" do
      expect(port).to be_input
    end

    it "returns false for output port" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_flags).and_return(Jack::FFI::Types::JackPortIsOutput)
      expect(port).not_to be_input
    end
  end

  describe "#output?" do
    it "returns false for input port" do
      expect(port).not_to be_output
    end
  end

  describe "#physical?" do
    it "returns false for non-physical port" do
      expect(port).not_to be_physical
    end

    it "returns true for physical port" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_flags)
        .and_return(Jack::FFI::Types::JackPortIsInput | Jack::FFI::Types::JackPortIsPhysical)
      expect(port).to be_physical
    end
  end

  describe "#mine?" do
    it "checks if port belongs to client" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_is_mine).and_return(1)
      expect(port).to be_mine
    end
  end

  describe "#connected_to?" do
    it "checks connection" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_connected_to).and_return(1)
      expect(port).to be_connected_to("other:out")
    end
  end

  describe "#connected_count" do
    it "returns connection count" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_connected).and_return(2)
      expect(port.connected_count).to eq(2)
    end
  end

  describe "#tie" do
    let(:other_port) { described_class.new(FFI::Pointer.new(0xABCD1234), client) }

    it "ties the port to another port" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_tie).and_return(0)

      expect { port.tie(other_port) }.not_to raise_error
      expect(Jack::FFI::LibJack).to have_received(:jack_port_tie).with(fake_handle, other_port.handle)
    end

    it "raises a clear error when tie support is unavailable" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_tie).and_raise(Jack::NotImplementedError)

      expect { port.tie(other_port) }.to raise_error(Jack::NotImplementedError, /Port tying/)
    end
  end

  describe "#untie" do
    it "unties the port" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_untie).and_return(0)

      expect { port.untie }.not_to raise_error
      expect(Jack::FFI::LibJack).to have_received(:jack_port_untie).with(fake_handle)
    end
  end

  describe "#rename" do
    it "renames port via jack_port_rename when available" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_rename).and_return(0)
      expect(port.rename("renamed")).to eq("renamed")
      expect(Jack::FFI::LibJack).to have_received(:jack_port_rename)
        .with(fake_client_handle, fake_handle, "renamed")
    end

    it "falls back to jack_port_set_name when jack_port_rename is unavailable" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_rename).and_raise(Jack::NotImplementedError)
      allow(Jack::FFI::LibJack).to receive(:jack_port_set_name).and_return(0)

      expect(port.rename("renamed")).to eq("renamed")
      expect(Jack::FFI::LibJack).to have_received(:jack_port_set_name).with(fake_handle, "renamed")
    end

    it "raises Jack::NotImplementedError when rename is unavailable" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_rename).and_raise(Jack::NotImplementedError)
      allow(Jack::FFI::LibJack).to receive(:jack_port_set_name).and_raise(Jack::NotImplementedError)

      expect { port.rename("renamed") }.to raise_error(Jack::NotImplementedError)
    end

    it "raises when rename fails" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_rename).and_return(-1)
      expect { port.rename("renamed") }.to raise_error(Jack::Error)
    end
  end

  describe "legacy latency helpers" do
    it "reads and writes the legacy latency value" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_get_latency).and_return(64)
      allow(Jack::FFI::LibJack).to receive(:jack_port_set_latency)

      expect(port.latency).to eq(64)

      port.latency = 96

      expect(Jack::FFI::LibJack).to have_received(:jack_port_set_latency).with(fake_handle, 96)
    end

    it "returns the total latency" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_get_total_latency).and_return(192)

      expect(port.total_latency).to eq(192)
      expect(Jack::FFI::LibJack).to have_received(:jack_port_get_total_latency).with(fake_client_handle, fake_handle)
    end

    it "recomputes the total latency" do
      allow(Jack::FFI::LibJack).to receive(:jack_recompute_total_latency).and_return(0)

      expect { port.recompute_total_latency }.not_to raise_error
      expect(Jack::FFI::LibJack).to have_received(:jack_recompute_total_latency).with(fake_client_handle, fake_handle)
    end
  end

  describe "#unregister" do
    it "unregisters the port" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_unregister).and_return(0)
      expect { port.unregister }.not_to raise_error
    end

    it "raises on failure" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_unregister).and_return(-1)
      expect { port.unregister }.to raise_error(Jack::Error)
    end
  end
end
