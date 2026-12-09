# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A fifth with one of its tones doubled, between the first chord and the last.
# It "functions best as an initial or closing chord, and should not occur in
# the middle of an exercise" (Salzer and Schachter, p. 29).
class HeadMusic::Style::Guidelines::AvoidOpenFifthChords < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  strength :weak, because: "very occasionally, for the sake of a good voice leading, the chord may stand outside the first or the last measure"
  scope :flow

  def marks
    middle_chords.select { |chord| open_fifth?(chord) }.map { |chord| mark_chord(chord) }
  end

  private

  def open_fifth?(chord)
    chord.notes.length > 2 && chord.parent_interval&.simple_number == 5
  end
end
