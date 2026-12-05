# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Parallel fifths, octaves, and unisons inside the bar, in eighteenth-century
# free counterpoint (Kennan, pp. 19-20, 46-47, 64). The second of the two is
# struck by both voices, each having moved, and follows the first in one of
# three ways:
#
# - at the very next attack: note against note, or "parallel octaves that may
#   be formed by the addition of notes" (p. 47);
# - a beat later or sooner, or with a single attack between, the first struck
#   by both voices too and the notes between in one voice only: the open and
#   the symmetrical parallels of Example 17, "the addition of intervening
#   notes in a 2:1 version will not destroy the feeling of parallelism"
#   (p. 47). An interval that both voices strike between the two separates
#   them, as it does note against note;
# - on the next beat, from an interval off the beat with one attack between:
#   "Parallel octaves and 5ths between part of one beat and the beginning of
#   the next beat are to be avoided, although those between the second note of
#   a group of four and the first note of the next group are the least
#   objectionable" (p. 64).
#
# A pair of downbeats is left to NoParallelPerfectOnDownbeats. A diminished
# fifth that moves straight to a perfect fifth is marked with them.
#
# Perfect fifths whose second is unessential are left (p. 47, Example 19).
# "In an unessential interval at least one of the notes is foreign to the
# harmony (nonharmonic). It then resolves to a harmony note or becomes
# harmonic itself as the other voice moves" (p. 30). So the second fifth
# falls off the strong beats, one of its notes is foreign to the chord
# HarmonyReader reads in its beat, and a foreign note goes on by step, as
# UnessentialInterval judges. On a beat the reader finds ambiguous each of
# its two chords must lack one of the notes; where either chord holds both,
# the mark stays.
class HeadMusic::Style::Guidelines::AvoidParallelPerfectWithinBar < HeadMusic::Style::Guidelines::NoParallelPerfect
  private

  def parallel_perfect_pairs
    (super + unequal_fifths).select { |first, second| !held_over?(second) && same_direction?(first, second) }
      .reject { |pair| pair.all? { |interval| fifth_of?(interval, :perfect?) } && unessential?(pair.last) }
      .sort_by { |pair| pair.map(&:position) }.uniq(&:last)
  end

  # "The consecutive 5ths illustrated in the next example are not considered
  # objectionable, since the second of the two is unessential. They may
  # therefore be used freely" (p. 47, Example 19). The harmony is that of
  # the two voices judged.
  def unessential?(interval)
    @unessential ||= HeadMusic::Style::Guideline::UnessentialInterval.new(harmony_reader)
    @unessential.unessential?(interval)
  end

  def harmony_reader
    HeadMusic::Analysis::HarmonyReader.new(flow, voices: [voice, cantus_firmus])
  end

  # "Any two parallel perfect 5ths are poor ... as is the succession of
  # diminished 5th to perfect 5th. In the case of the latter succession, a
  # further objection is that the dissonant diminished 5th is not resolved"
  # (p. 20, Example 3c). With a note between, it may have resolved.
  def unequal_fifths
    successive_pairs.select do |first, second|
      fifth_of?(first, :diminished?) && fifth_of?(second, :perfect?)
    end
  end

  def fifth_of?(interval, quality)
    interval.simple_number == 5 && interval.diatonic_interval.public_send(quality)
  end

  def interval_pairs
    (successive_pairs + struck_pairs + off_beat_pairs).uniq
      .reject { |pair| pair.all? { |interval| downbeat_position?(interval.position) } }
      .sort_by { |pair| pair.map(&:position) }
  end

  def successive_pairs
    attacks.each_cons(2).select(&:all?)
  end

  def struck_pairs
    attacks.compact.reject { |interval| held_over?(interval) }.each_cons(2)
      .select { |first, second| ticks_between(first, second) <= beat_ticks(first) || attacks_between(first, second) == 1 }
  end

  def attacks_between(first, second)
    pair_positions.count { |position| position > first.position && position < second.position }
  end

  # Less than a beat before a beat is off the beat.
  def off_beat_pairs
    attacks.each_cons(3).filter_map do |first, _between, second|
      [first, second] if first && second && on_beat?(second) && ticks_between(first, second) < beat_ticks(first)
    end
  end

  # The interval at each attack of either voice, nil where one is silent.
  def attacks
    @attacks ||= pair_positions.map { |position| interval_with_cantus(position) }
  end

  # A fifth answered by a twelfth in contrary motion, as two arpeggios make
  # them, is no parallel: "two voices move in parallel octaves" (p. 19). Nor
  # has a voice moved that strikes its pitch again.
  def same_direction?(first, second)
    rise = second.upper_pitch <=> first.upper_pitch
    rise.nonzero? && rise == (second.lower_pitch <=> first.lower_pitch)
  end

  def on_beat?(interval)
    position = interval.position
    position.subtick.zero? && (ticks_into_bar(position) % beat_ticks(interval)).zero?
  end

  def ticks_between(first, second)
    bars = second.position.bar_number - first.position.bar_number
    bars * bar_ticks(first) + ticks_into_bar(second.position) - ticks_into_bar(first.position)
  end

  def ticks_into_bar(position)
    (position.count - 1) * position.meter.ticks_per_count + position.tick
  end

  def beat_ticks(interval)
    bar_ticks(interval) / interval.position.meter.beats_per_bar
  end

  def bar_ticks(interval)
    meter = interval.position.meter
    meter.counts_per_bar * meter.ticks_per_count
  end
end
