# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline. A fifth or octave on a weak beat and the same one
# struck on the next downbeat are judged by the tones between them, as Salzer
# and Schachter give it for third species (p. 64).
class HeadMusic::Style::Guidelines::NoParallelPerfectAcrossBarline < HeadMusic::Style::Guidelines::NoParallelPerfect
  private

  def parallel_perfect_pairs
    super.select { |weak_interval, downbeat_interval| exposed?(weak_interval, downbeat_interval) }
  end

  # None or one tone between is too few; two serve unless a leap emphasizes
  # either interval; three or more separate them.
  def exposed?(weak_interval, downbeat_interval)
    return false if held_over?(downbeat_interval)

    case tones_between(weak_interval, downbeat_interval)
    when 0, 1 then true
    when 2 then [weak_interval, downbeat_interval].any? { |interval| leapt_into?(interval) }
    else false
    end
  end

  def tones_between(weak_interval, downbeat_interval)
    pair_positions.count { |position| position > weak_interval.position && position < downbeat_interval.position }
  end

  def leapt_into?(interval)
    note = voice.note_at(interval.position)
    previous = voice.note_preceding(interval.position)
    !!previous && HeadMusic::Analysis::MelodicInterval.new(previous, note).leap?
  end

  # Each weak-beat interval with the downbeat interval after it.
  def interval_pairs
    weak_beat_harmonic_intervals.filter_map do |weak_interval|
      next_downbeat = next_downbeat_interval(weak_interval)
      [weak_interval, next_downbeat] if next_downbeat
    end
  end

  def weak_beat_harmonic_intervals
    weak_beat_positions.filter_map { |position| interval_with_cantus(position) }
  end

  def weak_beat_positions
    notes.map(&:position).reject { |pos| downbeat_position?(pos) }
  end

  def next_downbeat_interval(weak_interval)
    next_downbeat = bar_downbeats.detect { |position| position > weak_interval.position }
    interval_with_cantus(next_downbeat) if next_downbeat
  end
end
