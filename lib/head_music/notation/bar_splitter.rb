module HeadMusic
  module Notation
    # Splits a voice event into one segment per bar it sounds in, for writers
    # that must write a note crossing a bar line as tied notes, one per bar.
    module BarSplitter
      # The fraction is of a whole note, and sounding: a tuplet piece's is
      # under its ratio. It is nil when the voice event fits its bar, so a
      # writer renders it from its own rhythmic duration and keeps the tied chain
      # as authored. The offset is the exact onset of the piece in its bar, and
      # elapsed how much of the voice event comes before it.
      Segment = Data.define(:voice_event, :bar_number, :fraction, :continues, :offset, :elapsed) do
        def initialize(voice_event:, bar_number:, fraction:, continues:, offset: nil, elapsed: 0)
          super
        end

        # Nil when no binary note value, or tied chain of them, spans the
        # fraction under the value's ratio.
        def rhythmic_duration
          duration = voice_event.rhythmic_duration
          return duration unless fraction

          ratio = duration.uniform_tuplet_ratio
          return mixed_ratio_duration if !ratio && duration.tuplet?

          DottedDuration.rhythmic_duration_for(fraction, tuplet: ratio)
        end

        def rhythmic_duration!(error_class)
          rhythmic_duration || raise(error_class, "cannot express the part of the note at #{voice_event.position} " \
            "in bar #{bar_number} in binary note values#{under_ratio}")
        end

        # Where the piece is written to start: its voice event's position, or
        # the downbeat of a later bar the event sounds on into.
        def start
          position = voice_event.position
          (bar_number == position.bar_number) ? position : voice_event.flow.position(bar_number, 1, 0)
        end

        def finish
          continues ? start.start_of_next_bar : voice_event.next_position
        end

        private

        # A chain mixing ratios is cut link by link, each piece under its own.
        def mixed_ratio_duration
          finish = elapsed + fraction
          pieces = BarSplitter.link_spans(voice_event).filter_map do |link, from, to|
            piece = [to, finish].min - [from, elapsed].max
            [piece, link.tuplet_ratio] if piece.positive?
          end
          durations = pieces.map { |piece, ratio| DottedDuration.rhythmic_duration_for(piece, tuplet: ratio) }
          DottedDuration.tied(durations) unless durations.include?(nil)
        end

        def under_ratio
          ratio = voice_event.rhythmic_duration.uniform_tuplet_ratio
          return "" unless ratio

          group = voice_event.voice.tuplet_at(voice_event.position)
          group ? " under the #{group}" : " under its #{ratio.to_a.join(":")} ratio"
        end
      end

      module_function

      def segments(voice_events)
        voice_events.flat_map { |voice_event| segments_of(voice_event) }
      end

      # Cut at the exact onset and length, so a rounded tuplet note splits
      # where its exact time crosses the barline.
      def segments_of(voice_event)
        bar_number, offset = exact_start(voice_event)
        length = voice_event.rhythmic_duration.fraction
        elapsed = 0
        segments = []
        loop do
          room = bar_length(voice_event.flow, bar_number) - offset
          break if length - elapsed <= room

          segments << Segment.new(voice_event, bar_number, room, true, offset, elapsed)
          elapsed += room
          bar_number += 1
          offset = 0
        end
        segments << Segment.new(voice_event, bar_number, segments.empty? ? nil : length - elapsed, false, offset, elapsed)
      end

      # The exact onset of a voice event in the bar of its position, as a
      # fraction of a whole note. A rounded position's onset may lie up to half
      # a subtick from it.
      def onset_in_bar(voice_event)
        offset_in_bar(voice_event.position) +
          voice_event.onset_remainder / HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_WHOLE
      end

      # The exact offset of a mark from its bar's start, as a fraction of a
      # whole note. Where a note starts at a rounded position, the mark is at
      # that note's exact onset, looked for first among the given voices.
      def mark_offset(flow, position, voices = [])
        voice_event = (voices + flow.voices).lazy.filter_map { |voice| voice.voice_event_at(position) }.first
        voice_event ? onset_in_bar(voice_event) : offset_in_bar(position)
      end

      # Each link of a voice event's chain with its exact start and end, as
      # fractions of a whole note from the event's onset.
      def link_spans(voice_event)
        from = 0
        voice_event.rhythmic_duration.values.map do |link|
          to = from + link.fraction
          [link, from, to].tap { from = to }
        end
      end

      def bar_length(flow, bar_number)
        meter = flow.meter_at(bar_number)
        Rational(meter.top_number, meter.bottom_number)
      end

      # The bar and exact offset where a voice event begins. A rounded onset
      # just before a barline belongs to the bar before.
      def exact_start(voice_event)
        bar_number = voice_event.position.bar_number
        offset = onset_in_bar(voice_event)
        return [bar_number, offset] unless offset.negative?

        previous = bar_number - 1
        [previous, offset + bar_length(voice_event.flow, previous)]
      end

      def offset_in_bar(position)
        meter = position.meter
        ticks = position.tick + Rational(position.subtick, HeadMusic::Time::SUBTICKS_PER_TICK)
        (position.count - 1 + ticks / meter.ticks_per_count) / meter.bottom_number
      end

      # The inverse of offset_in_bar: the position +offset+ of a whole note
      # into bar +bar_number+.
      def position_at(flow, bar_number, offset)
        meter = flow.meter_at(bar_number)
        count, count_part = (offset * meter.bottom_number).divmod(1)
        tick, tick_part = (count_part * meter.ticks_per_count).divmod(1)
        flow.position(bar_number, count + 1, tick, (tick_part * HeadMusic::Time::SUBTICKS_PER_TICK).round)
      end
    end
  end
end
