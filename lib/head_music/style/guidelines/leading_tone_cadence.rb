# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# The cadence of three or more voices. "The next-to-last measure must contain
# the two tones adjacent to the tonic: the leading tone (raised in minor) and
# the second step of the scale", in a chord that is "a complete sonority of
# three tones" and consonant, the diminished 6/3 counting as consonant, and
# "both the second and the seventh steps move to the tonic" (Salzer and
# Schachter, pp. 33-34). The remaining voice is free: the bass may leap a
# fourth or fifth to the tonic (Example 1-80).
#
# The leading tone is read by mode as ClausulaVera reads it: a half step below
# the tonic, but in Phrygian the whole step below, where the half step lies
# above.
class HeadMusic::Style::Guidelines::LeadingToneCadence < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  scope :flow

  def marks
    return [] if chords.length < 2 || cadence?

    mark_chords([approach, last_chord])
  end

  private

  def cadence?
    approach.complete? && consonant_chord?(approach) && holds_both_neighbors? && neighbors.all? { |note| steps_to_tonic?(note) }
  end

  def approach
    chords[-2]
  end

  def holds_both_neighbors?
    (neighbor_spellings - approach.spellings).empty?
  end

  # The notes of the approach chord on either tone adjacent to the tonic.
  def neighbors
    approach.notes.select { |note| neighbor_spellings.include?(note.spelling) }
  end

  def steps_to_tonic?(note)
    final = last_chord.note_of(note.voice)
    !final.nil? && tonic?(final) && step_between?(note, final)
  end

  def neighbor_spellings
    @neighbor_spellings ||= [leading_tone_spelling, key_signature.scale.spellings[1]].map do |spelling|
      HeadMusic::Rudiment::Spelling.get(spelling)
    end
  end

  def leading_tone_spelling
    return key_signature.scale.spellings[6] if mode == :phrygian

    HeadMusic::Rudiment::Key.for_signature(key_signature).leading_tone_spelling
  end
end
