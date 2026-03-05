#!/usr/bin/env ruby
# frozen_string_literal: true

require "jack"

Jack::Client.open("midi_monitor") do |jack|
  midi_in = jack.register_midi_input("in")

  jack.on_process do |nframes|
    midi_in.read_all_events(nframes).each do |event|
      if event.note_on?
        puts "Note ON:  ch=#{event.channel} note=#{event.note} vel=#{event.velocity}"
      elsif event.note_off?
        puts "Note OFF: ch=#{event.channel} note=#{event.note}"
      elsif event.control_change?
        puts "CC: ch=#{event.channel} cc=#{event.controller} val=#{event.cc_value}"
      elsif event.pitch_bend?
        puts "Pitch Bend: ch=#{event.channel} val=#{event.pitch_bend_value}"
      elsif event.program_change?
        puts "Program Change: ch=#{event.channel} prog=#{event.note}"
      end
    end
    0
  end

  jack.activate
  puts "MIDI Monitor running... Press Ctrl-C to quit"
  sleep
end
