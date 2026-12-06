# frozen_string_literal: true

module HeadMusic
  module Time
    # Converts between clock time (elapsed nanoseconds) and SMPTE timecode
    # (hours:minutes:seconds:frames) at a fixed framerate. This is independent
    # of tempo and meter: only the framerate and the timecode at clock time 0
    # determine the mapping.
    class SmpteConverter
      # Nanoseconds in one second.
      NANOSECONDS_PER_SECOND = 1_000_000_000.0

      attr_reader :framerate, :starting_smpte_timecode

      def initialize(framerate:, starting_smpte_timecode:)
        @framerate = framerate
        @starting_smpte_timecode = starting_smpte_timecode
      end

      # @param clock_position [ClockPosition] the clock time to convert
      # @return [SmpteTimecode] the corresponding SMPTE timecode
      def clock_to_smpte(clock_position)
        elapsed_seconds = clock_position.nanoseconds / NANOSECONDS_PER_SECOND
        total_frames = (elapsed_seconds * framerate).round + starting_smpte_timecode.to_total_frames
        SmpteTimecode.new(0, 0, 0, total_frames, framerate: framerate).normalize!
      end

      # @param smpte_timecode [SmpteTimecode] the SMPTE timecode to convert
      # @return [ClockPosition] the corresponding clock time
      def smpte_to_clock(smpte_timecode)
        elapsed_frames = smpte_timecode.to_total_frames - starting_smpte_timecode.to_total_frames
        elapsed_seconds = elapsed_frames / framerate.to_f
        ClockPosition.new((elapsed_seconds * NANOSECONDS_PER_SECOND).round)
      end
    end
  end
end
