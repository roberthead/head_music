# frozen_string_literal: true

module HeadMusic
  module Time
    # Measures musical positions in subticks along a meter map, so a span that
    # crosses a meter change counts each bar in its own meter.
    class MeterScale
      # The origin is where bar 0 would begin were the segment's meter in
      # force from there, so a position in the segment lies its count from
      # bar 0 past the origin.
      Segment = Data.define(:position, :meter, :offset, :origin)

      def initialize(meter_map)
        @segments = []
        meter_map.events.each do |event|
          offset = @segments.empty? ? 0 : subticks_in(@segments.last, event.position)
          @segments << Segment.new(event.position, event.meter, offset, offset - local_subticks(event.position, event.meter))
        end
      end

      def subticks_at(position)
        position = MusicalPosition.new(*position.to_a) unless position.is_a?(MusicalPosition)
        subticks_in(segment_for(position), position)
      end

      def position_at(subticks)
        segment = segment_for_subticks(subticks)
        MusicalPosition.new(0, MusicalPosition::FIRST_COUNT, 0, subticks - segment.origin).normalize!(segment.meter)
      end

      private

      def subticks_in(segment, position)
        segment.origin + local_subticks(position, segment.meter)
      end

      def segment_for(position)
        Time.in_force(@segments) { |segment| segment.position > position }
      end

      def segment_for_subticks(subticks)
        Time.in_force(@segments) { |segment| segment.offset > subticks }
      end

      def local_subticks(position, meter)
        counts = position.bar * meter.counts_per_bar + position.count - MusicalPosition::FIRST_COUNT
        (counts * meter.ticks_per_count + position.tick) * HeadMusic::Time::SUBTICKS_PER_TICK + position.subtick
      end
    end
  end
end
