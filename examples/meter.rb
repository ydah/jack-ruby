#!/usr/bin/env ruby
# frozen_string_literal: true

require "jack"

Jack::Client.open("meter") do |jack|
  input = jack.register_audio_input("in")

  jack.on_process do |nframes|
    buf = input.buffer_pointer(nframes)
    samples = buf.read_array_of_float(nframes)
    peak = samples.map(&:abs).max || 0.0
    db = peak > 0 ? 20.0 * Math.log10(peak) : -Float::INFINITY

    bar_len = [(peak * 50).to_i, 50].min
    bar = "#" * bar_len + " " * (50 - bar_len)
    $stdout.write "\r[#{bar}] #{db.round(1)} dB  "
    $stdout.flush
    0
  end

  jack.activate

  capture = jack.get_ports(flags: Jack::JackPortIsPhysical | Jack::JackPortIsOutput).first
  jack.connect(capture, "meter:in") if capture

  puts "Level meter running... Press Ctrl-C to quit"
  sleep
end
