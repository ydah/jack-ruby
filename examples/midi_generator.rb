#!/usr/bin/env ruby
# frozen_string_literal: true

require "jack"

Jack::Client.open("midi_gen") do |jack|
  midi_out = jack.register_midi_output("out")

  note = 60
  note_on = true
  frame_count = 0
  interval = jack.sample_rate / 2 # Toggle every 0.5 seconds

  jack.on_process do |nframes|
    midi_out.clear_buffer(nframes)

    if frame_count >= interval
      if note_on
        midi_out.write_event(0, [0x90, note, 100], nframes)
      else
        midi_out.write_event(0, [0x80, note, 0], nframes)
        note = (note + 1) % 128
      end
      note_on = !note_on
      frame_count = 0
    end

    frame_count += nframes
    0
  end

  jack.activate
  puts "MIDI Generator running... Press Ctrl-C to quit"
  sleep
end
