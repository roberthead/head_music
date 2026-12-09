# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Every chord is consonant, judged from its bass: a major or minor triad in
# 5/3 or 6/3 position, a diminished 6/3, or an incomplete chord. A fourth or a
# tritone between the upper voices is no fault where the bass supports it, and
# a second or seventh there is one whatever the bass (Salzer and Schachter,
# Counterpoint in Composition, pp. 26-28).
class HeadMusic::Style::Guidelines::ConsonantChords < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  scope :flow

  def marks
    chords.reject { |chord| consonant_chord?(chord) }.map { |chord| mark_chord(chord) }
  end
end
