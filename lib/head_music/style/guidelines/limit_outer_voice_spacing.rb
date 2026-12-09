# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# How far apart the highest and lowest voices lie. Between the first chord and
# the last "the fifth is the smallest interval possible between the outer
# voices", and "in general, the outer voices should not lie farther apart than
# two octaves ... Only when the top voice ascends or the bottom voice descends
# to a climax will wider spacing be justified" (Salzer and Schachter, p. 30).
# The climax is the highest pitch of the voice on top, or the lowest of the
# voice beneath.
class HeadMusic::Style::Guidelines::LimitOuterVoiceSpacing < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  WIDE_VIOLATION_KEY = "guidelines.limit_outer_voice_spacing.violations.wide"

  SMALLEST = 5
  WIDEST = 15

  scope :flow

  def self.violation_keys(config = {})
    super + [WIDE_VIOLATION_KEY]
  end

  def marks
    (cramped_chords + stretched_chords).map { |chord| HeadMusic::Style::Mark.for_all(outer_notes(chord)) }
  end

  # The cramped spacing, where both are found.
  def violation_key
    return self.class.violation_key if cramped_chords.any? || stretched_chords.empty?

    WIDE_VIOLATION_KEY
  end

  private

  def cramped_chords
    @cramped_chords ||= middle_chords.select { |chord| chord.outer_interval.number < SMALLEST }
  end

  def stretched_chords
    @stretched_chords ||= chords.select { |chord| chord.outer_interval.number > WIDEST && !climax?(chord) }
  end

  def climax?(chord)
    top, bass = chord.top_note, chord.bass_note
    top.pitch == top.voice.highest_pitch || bass.pitch == bass.voice.lowest_pitch
  end

  def outer_notes(chord)
    [chord.bass_note, chord.top_note]
  end
end
