# frozen_string_literal: true

module Jack
  module Midi
    class Event
      attr_reader :time, :data

      def initialize(time, data)
        @time = time
        @data = data.is_a?(Array) ? data : data.bytes
      end

      def status
        @data[0]
      end

      def channel
        return nil if sysex?

        status & 0x0F
      end

      def note_on?
        (status & 0xF0) == 0x90 && velocity > 0
      end

      def note_off?
        (status & 0xF0) == 0x80 || ((status & 0xF0) == 0x90 && velocity.zero?)
      end

      def control_change?
        (status & 0xF0) == 0xB0
      end

      def program_change?
        (status & 0xF0) == 0xC0
      end

      def pitch_bend?
        (status & 0xF0) == 0xE0
      end

      def aftertouch?
        (status & 0xF0) == 0xA0
      end

      def channel_pressure?
        (status & 0xF0) == 0xD0
      end

      def sysex?
        status == 0xF0
      end

      def note
        @data[1]
      end

      def velocity
        @data[2] || 0
      end

      def controller
        @data[1]
      end

      def cc_value
        @data[2]
      end

      def pitch_bend_value
        return nil unless pitch_bend?

        ((@data[2] << 7) | @data[1]) - 8192
      end

      def to_bytes
        @data.dup
      end
    end
  end
end
