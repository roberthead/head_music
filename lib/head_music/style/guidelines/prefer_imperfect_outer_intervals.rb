# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# The balance of the highest and lowest voices, which "should form a perfect
# two-part counterpoint" and "balance perfect and imperfect intervals, with
# the latter predominating. Too many perfect intervals in the outer voices
# will impede smooth forward motion" (Salzer and Schachter, p. 31).
#
# Marked when at least half of the outer intervals are unisons, fifths, or
# octaves, every chord counted, the first and last among them: the count by
# which Example 1-73 fails, with six of eleven.
class HeadMusic::Style::Guidelines::PreferImperfectOuterIntervals < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  strength :weak, because: "a perfect consonance is legal wherever this fires; only a preponderance of them is worth a word"
  scope :flow

  def marks
    return [] if perfect_chords.length * 2 < chords.length

    HeadMusic::Style::Mark.for_all(perfect_chords.flat_map { |chord| [chord.bass_note, chord.top_note] }.uniq)
  end

  private

  def perfect_chords
    @perfect_chords ||= chords.select { |chord| chord.outer_interval.perfect_consonance?(:two_part_harmony) }
  end
end
