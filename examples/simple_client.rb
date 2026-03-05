#!/usr/bin/env ruby
# frozen_string_literal: true

require "jack"

Jack::Client.open("simple") do |jack|
  puts "Client name: #{jack.name}"
  puts "Sample rate: #{jack.sample_rate}"
  puts "Buffer size: #{jack.buffer_size}"
  puts "Realtime: #{jack.realtime?}"

  jack.activate

  ports = jack.get_ports
  puts "\nAvailable ports:"
  ports.each { |p| puts "  #{p}" }

  puts "\nPress Ctrl-C to quit"
  sleep
end
