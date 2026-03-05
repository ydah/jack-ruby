# frozen_string_literal: true

RSpec.describe Jack::CallbackManager do
  subject(:manager) { described_class.new }

  describe "#register and #get" do
    it "stores and retrieves callbacks" do
      proc_obj = proc { |n| n * 2 }
      ffi_func = proc { |n, _| n * 2 }
      manager.register(:process, proc_obj, ffi_func)

      expect(manager.get(:process)).to equal(proc_obj)
    end
  end

  describe "#clear" do
    it "removes all callbacks" do
      manager.register(:process, proc {}, proc {})
      manager.register(:shutdown, proc {}, proc {})
      manager.clear

      expect(manager.get(:process)).to be_nil
      expect(manager.get(:shutdown)).to be_nil
    end
  end
end
