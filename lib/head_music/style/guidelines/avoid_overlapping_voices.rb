# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline. "If, without crossing parts, the lower voice moves
# to a tone higher than the preceding tone of the upper voice, or if the upper
# voice descends to a tone lower than the previous one of the lower voice, the
# parts are said to overlap" (Salzer and Schachter, p. 19).
class HeadMusic::Style::Guidelines::AvoidOverlappingVoices < HeadMusic::Style::Guideline
  def marks
    HeadMusic::Style::Mark.for_each(overlapped_notes)
  end

  private

  def overlapped_notes
    (overlapped_by(lower_voices, :>) + overlapped_by(higher_voices, :<)).uniq.sort_by(&:position)
  end

  # The other voice's operator reads "lies on the wrong side of": a lower
  # voice's tone is on the wrong side when it is above this voice's.
  def overlapped_by(other_voices, wrong_side)
    other_voices.flat_map do |other_voice|
      sonorities_with(other_voice).each_cons(2).filter_map do |before, after|
        next if crossed?(before, wrong_side) || crossed?(after, wrong_side)

        overlapped_note(before, after, wrong_side)
      end
    end
  end

  # This voice's tone that the two voices' motion overlaps: the one it moves
  # to, past the tone the other voice has just left, or the one it has just
  # left, which the other voice moves past. A held tone cannot be either,
  # since passing it would be a crossing.
  def overlapped_note(before, after, wrong_side)
    mine_before, others_before = before
    mine_after, others_after = after
    if others_before.pitch.public_send(wrong_side, mine_after.pitch)
      mine_after
    elsif others_after.pitch.public_send(wrong_side, mine_before.pitch)
      mine_before
    end
  end

  def crossed?(sonority, wrong_side)
    mine, others = sonority
    others.pitch.public_send(wrong_side, mine.pitch)
  end

  # Each moment either voice attacks while both sound, as this voice's note
  # and the other's.
  def sonorities_with(other_voice)
    positions.filter_map do |position|
      pair = [voice.note_at(position), other_voice.note_at(position)]
      pair if pair.all?
    end
  end
end
