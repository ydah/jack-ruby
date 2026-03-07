# frozen_string_literal: true

RSpec.describe Jack::UUID do
  describe ".generate_client" do
    it "returns a generated client UUID" do
      allow(Jack::FFI::LibJack).to receive(:jack_client_uuid_generate).and_return(101)

      expect(described_class.generate_client).to eq(101)
    end
  end

  describe ".generate_port" do
    it "returns a generated port UUID" do
      allow(Jack::FFI::LibJack).to receive(:jack_port_uuid_generate).with(7).and_return(707)

      expect(described_class.generate_port(7)).to eq(707)
    end
  end

  describe ".parse" do
    it "parses a UUID string into a numeric UUID" do
      allow(Jack::FFI::LibJack).to receive(:jack_uuid_parse) do |_value, pointer|
        pointer.write_uint64(99)
        0
      end

      expect(described_class.parse("uuid")).to eq(99)
    end
  end

  describe ".unparse" do
    it "formats a numeric UUID" do
      allow(Jack::FFI::LibJack).to receive(:jack_uuid_unparse) do |_uuid, pointer|
        pointer.write_string("formatted-uuid")
      end

      expect(described_class.unparse(99)).to eq("formatted-uuid")
    end
  end

  describe ".copy" do
    it "copies a UUID value" do
      allow(Jack::FFI::LibJack).to receive(:jack_uuid_copy) do |pointer, uuid|
        pointer.write_uint64(uuid)
      end

      expect(described_class.copy(88)).to eq(88)
    end
  end

  describe ".clear" do
    it "clears a UUID value" do
      allow(Jack::FFI::LibJack).to receive(:jack_uuid_clear) do |pointer|
        pointer.write_uint64(0)
      end

      expect(described_class.clear(88)).to eq(0)
    end
  end

  describe ".empty?" do
    it "returns true when the UUID is empty" do
      allow(Jack::FFI::LibJack).to receive(:jack_uuid_empty).with(0).and_return(1)

      expect(described_class).to be_empty(0)
    end
  end

  describe ".compare" do
    it "compares two UUID values" do
      allow(Jack::FFI::LibJack).to receive(:jack_uuid_compare).with(1, 2).and_return(-1)

      expect(described_class.compare(1, 2)).to eq(-1)
    end
  end

  describe ".to_index" do
    it "converts a UUID to an index" do
      allow(Jack::FFI::LibJack).to receive(:jack_uuid_to_index).with(77).and_return(12)

      expect(described_class.to_index(77)).to eq(12)
    end
  end
end
