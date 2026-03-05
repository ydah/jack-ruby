#!/usr/bin/env ruby
# frozen_string_literal: true

require "jack"

FREQUENCY = 440.0

Jack::Client.open("sine_gen") do |jack|
  output = jack.register_audio_output("out")
  phase = 0.0
  phase_inc = 2.0 * Math::PI * FREQUENCY / jack.sample_rate

  jack.on_process do |nframes|
    buf = output.buffer_pointer(nframes)
    nframes.times do |i|
      buf.put_float32(i * 4, Math.sin(phase))
      phase += phase_inc
      phase -= 2.0 * Math::PI if phase >= 2.0 * Math::PI
    end
    0
  end

  jack.activate

  playback = jack.get_ports(flags: Jack::JackPortIsPhysical | Jack::JackPortIsInput).first
  jack.connect("sine_gen:out", playback) if playback

  puts "Generating #{FREQUENCY}Hz sine wave... Press Ctrl-C to quit"
  sleep
end
