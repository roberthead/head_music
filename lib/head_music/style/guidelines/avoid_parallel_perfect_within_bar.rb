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
#   by both voices too: the open and the symmetrical parallels of Example 17,
#   "the addition of intervening notes in a 2:1 version will not destroy the
#   feeling of parallelism" (p. 47);
# - on the next beat, from an interval off the beat with one attack between:
#   "Parallel octaves and 5ths between part of one beat and the beginning of
#   the next beat are to be avoided, although those between the second note of
#   a group of four and the first note of the next group are the least
#   objectionable" (p. 64).
#
# A pair of downbeats is left to NoParallelPerfectOnDownbeats.
class HeadMusic::Style::Guidelines::AvoidParallelPerfectWithinBar < HeadMusic::Style::Guidelines::NoParallelPerfect
  private

  def parallel_perfect_pairs
    super.select { |first, second| !held_over?(second) && same_direction?(first, second) }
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
