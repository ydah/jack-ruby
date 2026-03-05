#!/usr/bin/env ruby
# frozen_string_literal: true

require "jack"

RECORD_SECONDS = 5

Jack::Client.open("recorder") do |jack|
  input = jack.register_audio_input("in")
  rb = Jack::RingBuffer.new(jack.sample_rate * 4 * RECORD_SECONDS * 2)

  jack.on_process do |nframes|
    buf = input.buffer_pointer(nframes)
    data = buf.read_bytes(nframes * 4)
    rb.write(data)
    0
  end

  jack.activate

  capture = jack.get_ports(flags: Jack::JackPortIsPhysical | Jack::JackPortIsOutput).first
  jack.connect(capture, "recorder:in") if capture

  puts "Recording #{RECORD_SECONDS} seconds..."
  sleep RECORD_SECONDS

  total = rb.read_space
  puts "Recorded #{total} bytes (#{total / 4} samples)"

  data = rb.read(total)
  File.binwrite("recording.raw", data)
  puts "Saved to recording.raw (32-bit float, #{jack.sample_rate}Hz, mono)"

  rb.free
end
