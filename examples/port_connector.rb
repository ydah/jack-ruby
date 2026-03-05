#!/usr/bin/env ruby
# frozen_string_literal: true

require "jack"

Jack::Client.open("connector") do |jack|
  jack.activate

  outputs = jack.get_ports(flags: Jack::JackPortIsPhysical | Jack::JackPortIsOutput)
  inputs  = jack.get_ports(flags: Jack::JackPortIsPhysical | Jack::JackPortIsInput)

  puts "Physical outputs: #{outputs}"
  puts "Physical inputs:  #{inputs}"

  # Connect first output to first input (loopback)
  if outputs.first && inputs.first
    jack.connect(outputs.first, inputs.first)
    puts "Connected #{outputs.first} -> #{inputs.first}"
  else
    puts "No physical ports found"
  end
end
