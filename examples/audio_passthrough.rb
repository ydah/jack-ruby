#!/usr/bin/env ruby
# frozen_string_literal: true

require "jack"

Jack::Client.open("passthrough") do |jack|
  input  = jack.register_audio_input("in")
  output = jack.register_audio_output("out")

  jack.on_process do |nframes|
    in_buf  = input.buffer_pointer(nframes)
    out_buf = output.buffer_pointer(nframes)
    out_buf.write_bytes(in_buf.read_bytes(nframes * 4))
    0
  end

  jack.on_shutdown do |_code, reason|
    puts "JACK shutdown: #{reason}"
    exit
  end

  jack.activate

  capture = jack.get_ports(flags: Jack::JackPortIsPhysical | Jack::JackPortIsOutput).first
  playback = jack.get_ports(flags: Jack::JackPortIsPhysical | Jack::JackPortIsInput).first
  jack.connect(capture, "passthrough:in") if capture
  jack.connect("passthrough:out", playback) if playback

  puts "Audio passthrough running... Press Ctrl-C to quit"
  sleep
end
