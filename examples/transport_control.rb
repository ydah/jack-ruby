#!/usr/bin/env ruby
# frozen_string_literal: true

require "jack"

Jack::Client.open("transport_ctl") do |jack|
  transport = jack.transport

  jack.activate

  transport.locate(0)
  transport.start
  sleep 2

  pos = transport.query
  puts "Position: frame=#{pos[:frame]} rate=#{pos[:frame_rate]}"
  puts "State: #{transport.state}"

  transport.stop
  puts "Transport stopped"
end
