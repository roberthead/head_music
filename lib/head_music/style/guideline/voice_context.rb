module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # The company the voice keeps: the other parts of the flow, sorted and
  # named the way a counterpoint rule asks after them.
  module VoiceContext
    protected

    def voices
      @voices ||= voice.flow.voices
    end

    def other_voices
      @other_voices ||= voices.reject { |part| part == voice }
    end

    def cantus_firmus
      @cantus_firmus ||= other_voices.detect(&:cantus_firmus?) || other_voices.first
    end

    def companion
      cantus_firmus
    end

    def companion_sounds?
      !!companion&.notes&.any?
    end

    # Both voices of the pair have notes to judge.
    def pair_sounds?
      notes.any? && companion_sounds?
    end

    def higher_voices
      @higher_voices ||= unsorted_higher_voices.sort_by(&:highest_pitch).reverse
    end

    def lower_voices
      @lower_voices ||= unsorted_lower_voices.sort_by(&:lowest_pitch).reverse
    end

    def downbeat_position?(position)
      position.count == 1 && position.tick.zero? && position.subtick.zero?
    end

    def strong_beat_position?(position)
      position.strong?
    end

    # The first strong beat after the position: later in its bar, or else the
    # next bar's downbeat.
    def next_strong_beat(position)
      strong_beats_in_bar(position.bar_number).detect { |beat| beat > position } || position.start_of_next_bar
    end

    def strong_beats_in_bar(bar_number)
      (1..voice.flow.meter_at(bar_number).counts_per_bar)
        .map { |count| HeadMusic::Content::Position.new(voice.flow, bar_number, count, 0) }
        .select(&:strong?)
    end

    # A suspension's shape without the tie: the pitch struck again on a beat
    # stronger than the one it was first attacked on.
    def restruck_on_stronger_beat?(note)
      line = note.voice.notes
      index = line.index(note)
      return false unless index&.positive?

      previous = line[index - 1]
      previous.pitch == note.pitch && previous.next_position == note.position &&
        previous.position.strength < note.position.strength
    end

    # Each bar measured in its own meter, so a distance may cross a meter change.
    def subticks_to(position)
      @meter_scale ||= HeadMusic::Time::MeterScale.new(voice.flow.conductor.meter_map)
      @meter_scale.subticks_at(position)
    end

    def bar_subticks(position)
      meter = position.meter
      meter.counts_per_bar * meter.ticks_per_count * HeadMusic::Time::SUBTICKS_PER_TICK
    end

    def bar_downbeats
      @bar_downbeats ||= bar_numbers.map { |bar| HeadMusic::Content::Position.new(voice.flow, bar, 1, 0) }
    end

    def bar_numbers
      sounding = voices.reject { |part| part.notes.empty? }
      return [] if sounding.empty?

      (sounding.map(&:earliest_bar_number).min..sounding.map(&:latest_bar_number).max).to_a
    end

    # From the first note of any voice to the last.
    def sounding_bars
      @sounding_bars ||= Range.new(*voices.flat_map(&:notes).map { |note| note.position.bar_number }.minmax)
    end

    def bass_voice?
      lower_voices.empty?
    end

    def unsorted_higher_voices
      other_voices.select { |part| on_side?(part, 1, :highest_pitch) }
    end

    def unsorted_lower_voices
      other_voices.select { |part| on_side?(part, -1, :lowest_pitch) }
    end

    # By where the part mostly sits, or by the extremes where the two never
    # sound apart.
    def on_side?(part, side, extreme)
      placement = placement_of(part)
      return placement == side if placement

      theirs = part.public_send(extreme)
      mine = public_send(extreme)
      !theirs.nil? && !mine.nil? && (theirs <=> mine) == side
    end

    # Where the other voice mostly sits against this one, 1 above or -1 below,
    # so a line that dips under its cantus firmus for a bar is still the upper
    # voice. A tie goes to the placement heard first. Nil where the two never
    # sound apart, which leaves the question to their extremes.
    def placement_of(part)
      placements = (voice.notes + part.notes).map(&:position).uniq.sort.filter_map do |position|
        mine = voice.note_at(position)
        theirs = part.note_at(position)
        theirs.pitch <=> mine.pitch if mine && theirs && theirs.pitch != mine.pitch
      end
      placements.tally.max_by { |_, count| count }&.first
    end
  end
end
