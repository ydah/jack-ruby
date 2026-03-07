# frozen_string_literal: true

RSpec.describe Jack::Client do
  let(:fake_handle) { FFI::Pointer.new(0xDEADBEEF) }
  let(:fake_port_handle) { FFI::Pointer.new(0xCAFEBABE) }

  before do
    allow(Jack::FFI::LibJack).to receive(:jack_client_open).and_return(fake_handle)
    allow(Jack::FFI::LibJack).to receive(:jack_get_client_name).and_return("test_client")
    allow(Jack::FFI::LibJack).to receive(:jack_get_sample_rate).and_return(48_000)
    allow(Jack::FFI::LibJack).to receive(:jack_get_buffer_size).and_return(1024)
    allow(Jack::FFI::LibJack).to receive(:jack_client_close).and_return(0)
    allow(Jack::FFI::LibJack).to receive(:jack_activate).and_return(0)
    allow(Jack::FFI::LibJack).to receive(:jack_deactivate).and_return(0)
  end

  describe ".new" do
    it "opens a client with the given name" do
      client = described_class.new("test_client")
      expect(client.name).to eq("test_client")
      expect(client.sample_rate).to eq(48_000)
      expect(client.buffer_size).to eq(1024)
      client.close
    end

    it "raises ClientOpenFailed when handle is null" do
      allow(Jack::FFI::LibJack).to receive(:jack_client_open).and_return(FFI::Pointer::NULL)
      expect { described_class.new("fail") }.to raise_error(Jack::ClientOpenFailed)
    end
  end

  describe ".open" do
    it "yields client and auto-closes" do
      described_class.open("test") do |client|
        expect(client.name).to eq("test_client")
        expect(client).not_to be_closed
      end
      expect(Jack::FFI::LibJack).to have_received(:jack_client_close)
    end

    it "returns client without block" do
      client = described_class.open("test")
      expect(client).to be_a(described_class)
      client.close
    end
  end

  describe "#activate / #deactivate" do
    it "activates and deactivates" do
      client = described_class.new("test")
      client.activate
      expect(client).to be_active
      client.deactivate
      expect(client).not_to be_active
      client.close
    end
  end

  describe "#close" do
    it "closes the client" do
      client = described_class.new("test")
      client.close
      expect(client).to be_closed
    end

    it "deactivates before closing if active" do
      client = described_class.new("test")
      client.activate
      client.close
      expect(Jack::FFI::LibJack).to have_received(:jack_deactivate)
    end
  end

  describe "#register_audio_input" do
    it "registers an audio input port" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_register).and_return(fake_port_handle)
      client = described_class.new("test")
      port = client.register_audio_input("in")
      expect(port).to be_a(Jack::AudioPort)
      client.close
    end

    it "raises PortRegistrationFailed on null handle" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_register).and_return(FFI::Pointer::NULL)
      client = described_class.new("test")
      expect { client.register_audio_input("in") }.to raise_error(Jack::PortRegistrationFailed)
      client.close
    end
  end

  describe "#register_midi_input" do
    it "registers a MIDI input port" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_register).and_return(fake_port_handle)
      client = described_class.new("test")
      port = client.register_midi_input("midi_in")
      expect(port).to be_a(Jack::MidiPort)
      client.close
    end
  end

  describe "#connect" do
    it "connects two ports" do
      allow(Jack::FFI::LibJack).to receive(:jack_connect).and_return(0)
      client = described_class.new("test")
      expect { client.connect("a:out", "b:in") }.not_to raise_error
      client.close
    end

    it "raises ConnectionFailed on error" do
      allow(Jack::FFI::LibJack).to receive(:jack_connect).and_return(-1)
      client = described_class.new("test")
      expect { client.connect("a:out", "b:in") }.to raise_error(Jack::ConnectionFailed)
      client.close
    end
  end

  describe "#disconnect" do
    it "disconnects two ports" do
      allow(Jack::FFI::LibJack).to receive(:jack_disconnect).and_return(0)
      client = described_class.new("test")
      expect { client.disconnect("a:out", "b:in") }.not_to raise_error
      client.close
    end
  end

  describe "#get_ports" do
    it "returns empty array for null pointer" do
      allow(Jack::FFI::LibJack).to receive(:jack_get_ports).and_return(FFI::Pointer::NULL)
      client = described_class.new("test")
      expect(client.get_ports).to eq([])
      client.close
    end
  end

  describe "#realtime?" do
    it "returns boolean" do
      allow(Jack::FFI::LibJack).to receive(:jack_is_realtime).and_return(1)
      client = described_class.new("test")
      expect(client).to be_realtime
      client.close
    end
  end

  describe "#cpu_load" do
    it "returns float" do
      allow(Jack::FFI::LibJack).to receive(:jack_cpu_load).and_return(25.5)
      client = described_class.new("test")
      expect(client.cpu_load).to eq(25.5)
      client.close
    end
  end

  describe "#max_cpu_load" do
    it "returns the peak CPU load" do
      allow(Jack::FFI::LibJack).to receive(:jack_max_cpu_load).and_return(40.25)
      client = described_class.new("test")
      expect(client.max_cpu_load).to eq(40.25)
      client.close
    end
  end

  describe "#thread_id" do
    it "returns JACK client thread id" do
      allow(Jack::FFI::LibJack).to receive(:jack_client_thread_id).and_return(12_345)
      client = described_class.new("test")
      expect(client.thread_id).to eq(12_345)
      client.close
    end
  end

  describe "statistics helpers" do
    it "returns max delayed usecs" do
      allow(Jack::FFI::LibJack).to receive(:jack_get_max_delayed_usecs).and_return(128.5)
      client = described_class.new("test")
      expect(client.max_delayed_usecs).to eq(128.5)
      client.close
    end

    it "returns xrun delayed usecs" do
      allow(Jack::FFI::LibJack).to receive(:jack_get_xrun_delayed_usecs).and_return(64.25)
      client = described_class.new("test")
      expect(client.xrun_delayed_usecs).to eq(64.25)
      client.close
    end

    it "resets max delayed usecs" do
      allow(Jack::FFI::LibJack).to receive(:jack_reset_max_delayed_usecs)
      client = described_class.new("test")
      client.reset_max_delayed_usecs
      expect(Jack::FFI::LibJack).to have_received(:jack_reset_max_delayed_usecs).with(fake_handle)
      client.close
    end
  end

  describe "real-time scheduling helpers" do
    it "returns real-time priorities" do
      allow(Jack::FFI::LibJack).to receive(:jack_client_real_time_priority).and_return(70)
      allow(Jack::FFI::LibJack).to receive(:jack_client_max_real_time_priority).and_return(95)
      client = described_class.new("test")
      expect(client.real_time_priority).to eq(70)
      expect(client.max_real_time_priority).to eq(95)
      client.close
    end

    it "acquires real-time scheduling with defaults" do
      allow(Jack::FFI::LibJack).to receive(:jack_client_thread_id).and_return(101)
      allow(Jack::FFI::LibJack).to receive(:jack_client_real_time_priority).and_return(70)
      allow(Jack::FFI::LibJack).to receive(:jack_acquire_real_time_scheduling).and_return(0)
      client = described_class.new("test")
      expect { client.acquire_real_time_scheduling }.not_to raise_error
      expect(Jack::FFI::LibJack).to have_received(:jack_acquire_real_time_scheduling).with(101, 70)
      client.close
    end

    it "raises when acquiring real-time scheduling fails" do
      allow(Jack::FFI::LibJack).to receive(:jack_acquire_real_time_scheduling).and_return(-1)
      client = described_class.new("test")
      expect {
        client.acquire_real_time_scheduling(thread_id: 7, priority: 80)
      }.to raise_error(Jack::Error)
      client.close
    end

    it "drops real-time scheduling" do
      allow(Jack::FFI::LibJack).to receive(:jack_drop_real_time_scheduling).and_return(0)
      client = described_class.new("test")
      expect { client.drop_real_time_scheduling(thread_id: 7) }.not_to raise_error
      expect(Jack::FFI::LibJack).to have_received(:jack_drop_real_time_scheduling).with(7)
      client.close
    end

    it "raises when dropping real-time scheduling fails" do
      allow(Jack::FFI::LibJack).to receive(:jack_drop_real_time_scheduling).and_return(-1)
      client = described_class.new("test")
      expect { client.drop_real_time_scheduling(thread_id: 7) }.to raise_error(Jack::Error)
      client.close
    end

    it "stops a JACK-created client thread" do
      allow(Jack::FFI::LibJack).to receive(:jack_client_stop_thread).and_return(0)
      client = described_class.new("test")
      expect { client.stop_thread(42) }.not_to raise_error
      expect(Jack::FFI::LibJack).to have_received(:jack_client_stop_thread).with(fake_handle, 42)
      client.close
    end

    it "kills a JACK-created client thread" do
      allow(Jack::FFI::LibJack).to receive(:jack_client_kill_thread).and_return(0)
      client = described_class.new("test")
      expect { client.kill_thread(42) }.not_to raise_error
      expect(Jack::FFI::LibJack).to have_received(:jack_client_kill_thread).with(fake_handle, 42)
      client.close
    end
  end

  describe "#on_process" do
    it "registers a process callback" do
      allow(Jack::FFI::LibJack).to receive(:jack_set_process_callback).and_return(0)
      client = described_class.new("test")
      client.on_process { |_nframes| 0 }
      expect(Jack::FFI::LibJack).to have_received(:jack_set_process_callback)
      client.close
    end
  end

  describe "#on_shutdown" do
    it "registers a shutdown callback" do
      allow(Jack::FFI::LibJack).to receive(:jack_on_info_shutdown)
      client = described_class.new("test")
      client.on_shutdown { |_code, _reason| }
      expect(Jack::FFI::LibJack).to have_received(:jack_on_info_shutdown)
      client.close
    end
  end

  describe "#on_port_rename" do
    it "registers a port rename callback" do
      allow(Jack::FFI::LibJack).to receive(:jack_set_port_rename_callback).and_return(0)
      client = described_class.new("test")
      client.on_port_rename { |_port_id, _old_name, _new_name| }
      expect(Jack::FFI::LibJack).to have_received(:jack_set_port_rename_callback)
      client.close
    end
  end

  describe "internal client helpers" do
    it "returns the internal client name and frees the returned string" do
      pointer = ::FFI::MemoryPointer.from_string("synth")
      allow(Jack::FFI::LibJack).to receive(:jack_get_internal_client_name).and_return(pointer)
      allow(Jack::FFI::LibJack).to receive(:jack_free)
      client = described_class.new("test")

      expect(client.internal_client_name(55)).to eq("synth")
      expect(Jack::FFI::LibJack).to have_received(:jack_get_internal_client_name).with(fake_handle, 55)
      expect(Jack::FFI::LibJack).to have_received(:jack_free).with(pointer)
      client.close
    end

    it "returns an internal client handle" do
      allow(Jack::FFI::LibJack).to receive(:jack_internal_client_handle).and_return(44)
      client = described_class.new("test")

      expect(client.internal_client_handle("synth")).to eq(44)
      client.close
    end

    it "loads an internal client with optional arguments" do
      allow(Jack::FFI::LibJack).to receive(:jack_internal_client_load).and_return(78)
      client = described_class.new("test")

      expect(client.load_internal_client("synth", load_name: "libsynth.so", load_init: "init")).to eq(78)
      expect(Jack::FFI::LibJack).to have_received(:jack_internal_client_load)
        .with(fake_handle, "synth", Jack::FFI::Types::JackLoadName | Jack::FFI::Types::JackLoadInit, kind_of(FFI::MemoryPointer), :string, "libsynth.so", :string, "init")
      client.close
    end

    it "unloads an internal client" do
      allow(Jack::FFI::LibJack).to receive(:jack_internal_client_unload).and_return(0)
      client = described_class.new("test")

      expect { client.unload_internal_client(78) }.not_to raise_error
      expect(Jack::FFI::LibJack).to have_received(:jack_internal_client_unload).with(fake_handle, 78)
      client.close
    end
  end

  describe "#transport" do
    it "returns a Transport instance" do
      client = described_class.new("test")
      expect(client.transport).to be_a(Jack::Transport)
      client.close
    end
  end

  describe "#session" do
    it "returns a Session instance" do
      client = described_class.new("test")
      expect(client.session).to be_a(Jack::Session)
      client.close
    end
  end

  describe "#metadata" do
    it "returns a Metadata instance" do
      client = described_class.new("test")
      expect(client.metadata).to be_a(Jack::Metadata)
      client.close
    end
  end
end
