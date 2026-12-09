# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Two voices moving the same way into a unison, fifth, or octave, in a
# texture of any number of voices. "Between outer voices the rule of two-part
# writing continues to prevail", and "between an inner voice and one of the
# outer parts ... we can approach a perfect consonance in similar motion" if
# "the remaining outer voice" moves "in contrary direction to offset the
# similar motion", and, between the top and middle voices, if the top voice
# does "not move by skip" (Salzer and Schachter, p. 32, Examples 1-74 and
# 1-75).
#
# At the close, "the similar motion into the octave is acceptable here even
# between outer parts" where the lowest voice reaches the tonic "by the leap
# of a fourth or fifth" (p. 34, Example 1-80).
#
# The outer voices are the highest and lowest of the chord arrived at, and a
# voice that holds or repeats its pitch has not moved. The same perfect
# consonance twice in a row is left to NoParallelPerfect.
class HeadMusic::Style::Guidelines::LimitSimilarMotionToPerfection < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  scope :flow

  CADENTIAL_LEAPS = [4, 5].freeze
  CLOSING_INTERVALS = [1, 8].freeze

  # Two voices of a chord, and how each arrived there from the chord before.
  Approach = Struct.new(:earlier, :later, :arrival) do
    def notes
      departure + arrival
    end

    def similar_into_perfection?
      direction.nonzero? && directions.uniq.one? && interval.perfect_consonance?(:two_part_harmony)
    end

    def interval
      interval_between(arrival)
    end

    # The same perfect consonance twice is NoParallelPerfect's to mark.
    def parallel?
      before = interval_between(departure)
      before.perfect_consonance?(:two_part_harmony) && before.simple_steps == interval.simple_steps
    end

    def outer?
      remaining_outer_notes.empty?
    end

    def offset_by_remaining_outer_voices?
      remaining_outer_notes.all? { |note| direction_of(note) == -direction }
    end

    def top_voice_skips?
      remaining_outer_notes.none? { |note| note.equal?(later.top_note) } && !melodic_interval_of(later.top_note).step?
    end

    def bass_leaps?(numbers)
      leap = melodic_interval_of(later.bass_note)
      leap.perfect? && numbers.include?(leap.simple_number)
    end

    private

    def departure
      arrival.map { |note| earlier.note_of(note.voice) }
    end

    def direction
      directions.first
    end

    def directions
      arrival.map { |note| direction_of(note) }
    end

    def direction_of(note)
      note.pitch.midi_note_number <=> earlier.note_of(note.voice).pitch.midi_note_number
    end

    def melodic_interval_of(note)
      HeadMusic::Analysis::MelodicInterval.new(earlier.note_of(note.voice), note)
    end

    def remaining_outer_notes
      [later.bass_note, later.top_note] - arrival
    end

    def interval_between(notes)
      HeadMusic::Analysis::DiatonicInterval.new(*notes.map(&:pitch))
    end
  end

  def marks
    progressions.flat_map { |earlier, later| faults(earlier, later) }
      .map { |approach| HeadMusic::Style::Mark.for_all(approach.notes) }
  end

  private

  def faults(earlier, later)
    later.notes.combination(2)
      .map { |arrival| Approach.new(earlier, later, arrival) }
      .select { |approach| approach.similar_into_perfection? && !approach.parallel? && !excused?(approach) }
  end

  def excused?(approach)
    return closing_octave?(approach) if approach.outer?

    approach.offset_by_remaining_outer_voices? && !approach.top_voice_skips?
  end

  def closing_octave?(approach)
    approach.later.equal?(last_chord) &&
      CLOSING_INTERVALS.include?(approach.interval.simple_number) &&
      approach.bass_leaps?(CADENTIAL_LEAPS)
  end
end
