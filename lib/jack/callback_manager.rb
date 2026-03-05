# frozen_string_literal: true

module Jack
  class CallbackManager
    def initialize
      @callbacks = {}
      @ffi_procs = {}
      @mutex = Mutex.new
    end

    def register(type, proc_obj, ffi_func)
      @mutex.synchronize do
        @callbacks[type] = proc_obj
        @ffi_procs[type] = ffi_func
      end
    end

    def get(type)
      @mutex.synchronize { @callbacks[type] }
    end

    def clear
      @mutex.synchronize do
        @callbacks.clear
        @ffi_procs.clear
      end
    end
  end
end
