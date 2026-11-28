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
  def overlapped_by(companions, wrong_side)
    companions.flat_map do |other_voice|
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

  # Each moment either voice attacks, as this voice's tone and the other's. A
  # voice that rests keeps the tone it last sounded, which is its preceding
  # tone when it or the other next moves.
  def sonorities_with(other_voice)
    mine = theirs = nil
    attacks_with(other_voice).filter_map do |position|
      mine = voice.note_at(position) || mine
      theirs = other_voice.note_at(position) || theirs
      [mine, theirs] if mine && theirs
    end
  end

  def attacks_with(other_voice)
    (voice.notes + other_voice.notes).map(&:position).sort.uniq(&:to_s)
  end
end
