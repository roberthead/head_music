module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # How a line goes on from one of its notes: the note, the two after it, and
  # the intervals between them, read with the dissonance test of the figures
  # that asked.
  class Departure
    def initialize(notes, intervals, dissonant)
      @note, @landing, @beyond = notes
      @step, @onward = intervals
      @dissonant = dissonant
    end

    # Kennan's one rule for the passing tone, neighbor tone, appoggiatura,
    # suspension, and retardation: the note steps to a consonance, or to one
    # more dissonance that steps on the same way to a consonance. However the
    # note was reached.
    def resolved_by_step?
      return false unless whole_or_half_step?(@step)
      return true if consonant?(@landing)

      whole_or_half_step?(@onward) && @onward.direction == @step.direction && consonant?(@beyond)
    end

    # The next note's pitch, sounded early, where that note is consonant.
    def anticipation?
      !@landing.nil? && @landing.pitch == @note.pitch && consonant?(@landing)
    end

    private

    # An augmented second is a second by name and a leap to the ear.
    def whole_or_half_step?(interval)
      !interval.nil? && interval.step? && (interval.major? || interval.minor?)
    end

    def consonant?(note)
      !@dissonant.call(note)
    end
  end
end
