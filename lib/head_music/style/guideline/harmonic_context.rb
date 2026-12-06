module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # What sounds together: the intervals between this voice and the cantus
  # firmus, and the motion from one to the next.
  module HarmonicContext
    protected

    # The motion into each downbeat, from the sonority struck just before it:
    # a note tied over the bar line arrives by oblique motion, and a florid
    # line arrives from its last note, not from the downbeat a bar earlier.
    def motions
      @motions ||= harmonic_intervals.each_cons(2).filter_map do |before, arrival|
        HeadMusic::Analysis::Motion.new(before, arrival) if downbeat_position?(arrival.position)
      end
    end

    def downbeat_harmonic_intervals
      @downbeat_harmonic_intervals ||= bar_downbeats.filter_map { |position| interval_with_cantus(position) }
    end

    def harmonic_intervals
      @harmonic_intervals ||= positions.filter_map { |position| interval_with_cantus(position) }
    end

    # Nil where the voice or the cantus firmus is silent, so nothing sounds
    # together.
    def interval_with_cantus(position)
      interval = HeadMusic::Analysis::HarmonicInterval.new(cantus_firmus, voice, position)
      interval if interval.notes.length == 2
    end

    # The harmony of this voice and its cantus firmus alone.
    def pair_harmony
      @pair_harmony ||= HeadMusic::Analysis::HarmonyReader.new(voice.flow, voices: [voice, cantus_firmus])
    end

    def dissonant_with_cantus_at?(position)
      interval_with_cantus(position)&.dissonance?(:two_part_harmony) || false
    end

    def consonant_with_cantus_at?(position)
      interval_with_cantus(position)&.consonance?(:two_part_harmony) || false
    end

    # Every moment this voice or its cantus firmus attacks: the tones that lie
    # between two of their intervals, whatever a third voice does meanwhile.
    def pair_positions
      @pair_positions ||= [voice, cantus_firmus].compact.flat_map(&:notes).map(&:position).sort.uniq(&:to_s)
    end

    # Every moment any voice attacks, so an interval is measured wherever one
    # could have been heard.
    def positions
      @positions ||= voices.flat_map(&:notes).map(&:position).sort.uniq(&:to_s)
    end
  end
end
