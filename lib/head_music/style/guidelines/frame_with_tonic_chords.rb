# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# The first chord and the last are tonic chords in 5/3 position, complete or
# not: the tonic in the lowest voice, the upper voices on the tonic, its third,
# or its fifth, and no tone doubled but the tonic. "The first measure must
# contain the tonic in the lowest part if the key is to be defined ... No tone
# should be doubled but the tonic", and the top voice may take the third
# (Salzer and Schachter, pp. 32-33). The 6/3 and the sixth with doubling
# "cannot begin or end an exercise" (pp. 27 and 29), and "the tonic is the tone
# to double in the first or last measure" (p. 30).
class HeadMusic::Style::Guidelines::FrameWithTonicChords < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  CLOSING_VIOLATION_KEY = "guidelines.frame_with_tonic_chords.violations.closing"

  TONIC_CHORD_INTERVALS = [1, 3, 5, 8].freeze

  scope :flow

  def self.violation_keys(config = {})
    super + [CLOSING_VIOLATION_KEY]
  end

  def marks
    faulty_ends.map { |chord| mark_chord(chord) }
  end

  # The opening, where both ends are at fault.
  def violation_key
    return self.class.violation_key if faulty_ends.empty? || faulty_ends.include?(first_chord)

    CLOSING_VIOLATION_KEY
  end

  private

  def faulty_ends
    @faulty_ends ||= [first_chord, last_chord].compact.uniq.reject { |chord| tonic_chord?(chord) }
  end

  def tonic_chord?(chord)
    chord.bass_note.spelling == tonic_spelling &&
      chord.intervals_above_bass.all? { |interval| TONIC_CHORD_INTERVALS.include?(interval.simple_number) } &&
      (chord.doubled_spellings - [tonic_spelling]).empty?
  end
end
