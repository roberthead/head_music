# frozen_string_literal: true

module HeadMusic
  module Time
    # Measures musical positions in subticks along a meter map, so a span that
    # crosses a meter change counts each bar in its own meter.
    class MeterScale
      Segment = Data.define(:position, :meter, :offset)

      def initialize(meter_map)
        @segments = []
        meter_map.events.each do |event|
          offset = @segments.empty? ? 0 : subticks_in(@segments.last, event.position)
          @segments << Segment.new(event.position, event.meter, offset)
        end
      end

      def subticks_at(position)
        position = MusicalPosition.new(*position.to_a) unless position.is_a?(MusicalPosition)
        subticks_in(segment_for(position), position)
      end

      def position_at(subticks)
        segment = segment_for_subticks(subticks)
        local = subticks - segment.offset + local_subticks(segment.position, segment.meter)
        MusicalPosition.new(0, MusicalPosition::FIRST_COUNT, 0, local).normalize!(segment.meter)
      end

      private

      def subticks_in(segment, position)
        segment.offset + local_subticks(position, segment.meter) - local_subticks(segment.position, segment.meter)
      end

      def segment_for(position)
        tuple = position.to_a
        index = @segments.bsearch_index { |segment| (segment.position.to_a <=> tuple).positive? }
        @segments[index ? [index - 1, 0].max : -1]
      end

      def segment_for_subticks(subticks)
        index = @segments.bsearch_index { |segment| segment.offset > subticks }
        @segments[index ? [index - 1, 0].max : -1]
      end

      def local_subticks(position, meter)
        counts = position.bar * meter.counts_per_bar + position.count - MusicalPosition::FIRST_COUNT
        (counts * meter.ticks_per_count + position.tick) * HeadMusic::Time::SUBTICKS_PER_TICK + position.subtick
      end
    end
  end
end
