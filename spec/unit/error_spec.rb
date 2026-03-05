# frozen_string_literal: true

RSpec.describe Jack::Error do
  it "is a StandardError" do
    expect(described_class).to be < StandardError
  end
end

RSpec.describe Jack::ClientOpenFailed do
  it "decodes status flags" do
    error = described_class.new(Jack::FFI::Types::JackServerFailed | Jack::FFI::Types::JackFailure)
    expect(error.message).to include("Failure")
    expect(error.message).to include("Server failed")
    expect(error.status).to eq(0x11)
  end
end

RSpec.describe Jack::ConnectionFailed do
  it "is a Jack::Error" do
    expect(described_class).to be < Jack::Error
  end
end

RSpec.describe Jack::PortRegistrationFailed do
  it "is a Jack::Error" do
    expect(described_class).to be < Jack::Error
  end
end
