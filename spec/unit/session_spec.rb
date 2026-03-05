# frozen_string_literal: true

RSpec.describe Jack::Session do
  let(:fake_handle) { FFI::Pointer.new(0xDEADBEEF) }
  let(:client) do
    instance_double(Jack::Client, handle: fake_handle, callback_manager: Jack::CallbackManager.new)
  end

  subject(:session) { described_class.new(client) }

  describe "#uuid" do
    it "returns client UUID" do
      allow(Jack::FFI::LibJack).to receive(:jack_client_get_uuid).and_return("abc-123")
      expect(session.uuid).to eq("abc-123")
    end
  end
end
