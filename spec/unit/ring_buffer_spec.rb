# frozen_string_literal: true

RSpec.describe Jack::RingBuffer do
  let(:fake_handle) { FFI::Pointer.new(0xBEEFCAFE) }

  before do
    allow(Jack::FFI::LibJack).to receive(:jack_ringbuffer_create).and_return(fake_handle)
    allow(Jack::FFI::LibJack).to receive(:jack_ringbuffer_free)
  end

  describe ".new" do
    it "creates a ring buffer" do
      rb = described_class.new(4096)
      expect(rb).to be_a(described_class)
      rb.free
    end

    it "raises on null handle" do
      allow(Jack::FFI::LibJack).to receive(:jack_ringbuffer_create).and_return(FFI::Pointer::NULL)
      expect { described_class.new(4096) }.to raise_error(Jack::Error)
    end
  end

  describe "#read_space / #write_space" do
    it "returns space values" do
      allow(Jack::FFI::LibJack).to receive(:jack_ringbuffer_read_space).and_return(100)
      allow(Jack::FFI::LibJack).to receive(:jack_ringbuffer_write_space).and_return(3996)
      rb = described_class.new(4096)
      expect(rb.read_space).to eq(100)
      expect(rb.write_space).to eq(3996)
      rb.free
    end
  end

  describe "#reset" do
    it "resets the buffer" do
      allow(Jack::FFI::LibJack).to receive(:jack_ringbuffer_reset)
      rb = described_class.new(4096)
      rb.reset
      expect(Jack::FFI::LibJack).to have_received(:jack_ringbuffer_reset)
      rb.free
    end
  end

  describe "#reset_size" do
    it "resizes the buffer when supported" do
      allow(Jack::FFI::LibJack).to receive(:jack_ringbuffer_reset_size)
      rb = described_class.new(4096)
      rb.reset_size(2048)
      expect(Jack::FFI::LibJack).to have_received(:jack_ringbuffer_reset_size).with(fake_handle, 2048)
      rb.free
    end

    it "raises a clear error when resizing is unavailable" do
      allow(Jack::FFI::LibJack).to receive(:jack_ringbuffer_reset_size).and_raise(Jack::NotImplementedError)
      rb = described_class.new(4096)

      expect { rb.reset_size(2048) }.to raise_error(Jack::NotImplementedError, /Ring buffer resizing/)
      rb.free
    end
  end

  describe "#mlock" do
    it "locks memory" do
      allow(Jack::FFI::LibJack).to receive(:jack_ringbuffer_mlock).and_return(0)
      rb = described_class.new(4096)
      expect { rb.mlock }.not_to raise_error
      rb.free
    end
  end

  describe "#free" do
    it "frees the buffer" do
      rb = described_class.new(4096)
      rb.free
      expect(Jack::FFI::LibJack).to have_received(:jack_ringbuffer_free)
    end

    it "is idempotent" do
      rb = described_class.new(4096)
      rb.free
      rb.free
      expect(Jack::FFI::LibJack).to have_received(:jack_ringbuffer_free).once
    end
  end
end
