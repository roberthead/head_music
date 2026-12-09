# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# One tone in every voice. "The tripled tone becomes so emphasized that it
# tends to interrupt and check the preceding contrapuntal flow", so it "must
# never be used in an exercise except in the first or the last measure"
# (Salzer and Schachter, pp. 28-29).
class HeadMusic::Style::Guidelines::AvoidTripledTones < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  scope :flow

  def marks
    middle_chords.select(&:tripled?).map { |chord| mark_chord(chord) }
  end
end
