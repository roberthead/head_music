# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline. A voice overlaps when, without crossing, it moves
# past the tone the other voice has just left (Salzer and Schachter, p. 19).
class HeadMusic::Style::Guidelines::AvoidOverlappingVoices < HeadMusic::Style::Guideline
  scope :texture

  def marks
    overlaps.map { |tones| HeadMusic::Style::Mark.for_all(tones) }
  end

  private

  def overlaps
    return [] unless pair_sounds?

    sonorities.each_cons(2).filter_map do |before, after|
      tones = wrong_sides.flat_map do |wrong_side|
        next [] if crossed?(before, wrong_side) || crossed?(after, wrong_side)

        overlapping_tones(before, after, wrong_side)
      end
      tones if tones.any?
    end
  end

  # The operator reads "the companion's tone lies on the wrong side of this
  # voice's": below it when the companion is the higher voice. Where the two
  # never sound apart, either side may be the wrong one, and a motion that
  # overlaps from both is one overlap.
  def wrong_sides
    @wrong_sides ||= case placement
    when 1 then [:<]
    when -1 then [:>]
    else %i[< >]
    end
  end

  # Where the companion mostly sits, as VoiceContext#placement_of reads it,
  # from the tones already walked rather than a lookup at each attack.
  def placement
    placements = sounding_tones.filter_map do |mine, theirs|
      theirs.pitch <=> mine.pitch if mine && theirs && theirs.pitch != mine.pitch
    end
    placements.tally.max_by { |_, count| count }&.first
  end

  # Both tones of each overlap: one voice's tone and the tone the other moves
  # past, or has just left. A held tone cannot be either, since passing it
  # would be a crossing.
  def overlapping_tones(before, after, wrong_side)
    mine_before, others_before = before
    mine_after, others_after = after
    tones = []
    tones += [mine_after, others_before] if others_before.pitch.public_send(wrong_side, mine_after.pitch)
    tones += [mine_before, others_after] if others_after.pitch.public_send(wrong_side, mine_before.pitch)
    tones
  end

  def crossed?(sonority, wrong_side)
    mine, others = sonority
    others.pitch.public_send(wrong_side, mine.pitch)
  end

  # Each moment either voice attacks, as this voice's tone and the
  # companion's. A voice that rests keeps the tone it last sounded, which is
  # its preceding tone when it or the other next moves.
  def sonorities
    mine = theirs = nil
    sounding_tones.filter_map do |sounding_mine, sounding_theirs|
      mine = sounding_mine || mine
      theirs = sounding_theirs || theirs
      [mine, theirs] if mine && theirs
    end
  end

  # The tone each voice sounds at each moment either attacks, nil where it
  # rests: one walk along both lines.
  def sounding_tones
    @sounding_tones ||= sounding_along(voice).zip(sounding_along(companion))
  end

  def sounding_along(line)
    tones = line.notes
    index = 0
    pair_positions.map do |position|
      index += 1 while index + 1 < tones.length && tones[index + 1].position <= position
      tone = tones[index]
      tone if tone && position.within_voice_event?(tone)
    end
  end
end
