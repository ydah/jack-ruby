# frozen_string_literal: true

module Jack
  class AudioPort < Port
    def read_buffer(nframes)
      ptr = buffer_pointer(nframes)
      ptr.read_array_of_float(nframes)
    end

    def write_buffer(samples, nframes)
      ptr = buffer_pointer(nframes)
      ptr.write_array_of_float(samples[0, nframes])
    end

    def buffer_pointer(nframes)
      FFI::LibJack.jack_port_get_buffer(@handle, nframes)
    end
  end
end
