# frozen_string_literal: true

module Jack
  module FFI
    module Structs
      class JackLatencyRange < ::FFI::Struct
        layout :min, :uint32,
               :max, :uint32
      end

      class JackPosition < ::FFI::Struct
        layout :unique_1,          :uint64,
               :usecs,             :uint64,
               :frame_rate,        :uint32,
               :frame,             :uint32,
               :valid,             :int,
               :bar,               :int32,
               :beat,              :int32,
               :tick,              :int32,
               :bar_start_tick,    :double,
               :beats_per_bar,     :float,
               :beat_type,         :float,
               :ticks_per_beat,    :double,
               :beats_per_minute,  :double,
               :frame_time,        :double,
               :next_time,         :double,
               :bbt_offset,        :uint32,
               :audio_frames_per_video_frame, :float,
               :video_offset,      :uint32,
               :tick_double,       :double,
               :padding,           [:int32, 5],
               :unique_2,          :uint64
      end

      class JackTransportInfo < ::FFI::Struct
        layout :frame_rate,        :uint32,
               :usecs,             :uint64,
               :valid,             :int,
               :transport_state,   :int,
               :frame,             :uint32,
               :loop_start,        :uint32,
               :loop_end,          :uint32,
               :smpte_offset,      :long,
               :smpte_frame_rate,  :float,
               :bar,               :int,
               :beat,              :int,
               :tick,              :int,
               :bar_start_tick,    :double,
               :beats_per_bar,     :float,
               :beat_type,         :float,
               :ticks_per_beat,    :double,
               :beats_per_minute,  :double
      end

      class JackMidiEvent < ::FFI::Struct
        layout :time,   :uint32,
               :size,   :size_t,
               :buffer, :pointer
      end

      class JackSessionCommand < ::FFI::Struct
        layout :uuid,    :string,
               :name,    :string,
               :command, :string,
               :flags,   :int
      end

      class RingBufferData < ::FFI::Struct
        layout :buf, :pointer,
               :len, :size_t
      end
    end
  end
end
