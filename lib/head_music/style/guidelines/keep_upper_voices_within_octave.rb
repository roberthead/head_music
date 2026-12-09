# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Each voice above the bass within an octave of the next. "As a general rule,
# the upper parts should lie within the compass of an octave; the lowest and
# middle parts can exceed this limit." Where the wider spacing is reached by
# the higher voice moving up as the lower moves down, "good and logical linear
# progression will justify temporarily poor spacing. As soon as possible,
# however, normal spacing should be restored" (Salzer and Schachter, p. 30,
# Example 1-70): the chord so entered is excused, and those after it are not.
class HeadMusic::Style::Guidelines::KeepUpperVoicesWithinOctave < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  strength :weak, because: "the octave is a general rule, and voice leading takes precedence over vertical sonority"
  scope :flow

  OCTAVE = 8

  def marks
    chords.flat_map { |chord| wide_pairs(chord) }.map { |pair| HeadMusic::Style::Mark.for_all(pair) }
  end

  private

  def wide_pairs(chord)
    chord.upper_notes.each_cons(2).select { |pair| wide?(pair) && !entered_contrarily?(chord, pair) }
  end

  def wide?(pair)
    HeadMusic::Analysis::DiatonicInterval.new(*pair.map(&:pitch)).number > OCTAVE
  end

  def entered_contrarily?(chord, pair)
    before = previous_notes(chord, pair)
    return false unless before&.all? && !wide?(before.sort_by { |note| note.pitch.midi_note_number })

    before.zip(pair).map { |earlier, later| later.pitch.midi_note_number <=> earlier.pitch.midi_note_number } == [-1, 1]
  end

  # The notes the two voices sounded in the chord directly before.
  def previous_notes(chord, pair)
    earlier, _later = progressions.detect { |_earlier, later| later.equal?(chord) }
    earlier && pair.map { |note| earlier.note_of(note.voice) }
  end
end
