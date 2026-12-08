# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline. A fifth or octave struck off the downbeat and the
# same one struck on the next downbeat are judged by the tones between them, as
# Salzer and Schachter give it for third species (p. 64).
class HeadMusic::Style::Guidelines::NoParallelPerfectAcrossBarline < HeadMusic::Style::Guidelines::NoParallelPerfect
  scope :texture

  private

  def parallel_perfect_pairs
    super.select { |weak_interval, downbeat_interval| exposed?(weak_interval, downbeat_interval) }
  end

  # A voice that strikes its pitch again has not moved, any more than one that
  # holds it.
  def oblique?(first, second)
    first.notes.any? { |note| second.notes.any? { |other| other.voice == note.voice && other.pitch == note.pitch } }
  end

  # None or one tone between is too few; two serve unless a leap emphasizes
  # either interval; three or more separate them.
  def exposed?(weak_interval, downbeat_interval)
    return false if held_over?(downbeat_interval)

    case positions_between(weak_interval, downbeat_interval).length
    when 0, 1 then true
    when 2 then emphasized?(weak_interval, downbeat_interval)
    else false
    end
  end

  def positions_between(weak_interval, downbeat_interval)
    pair_positions.select { |position| position > weak_interval.position && position < downbeat_interval.position }
  end

  # The leap is the moving line's: a voice that holds its tone through the
  # tones between, as a cantus firmus does, emphasizes neither interval.
  def emphasized?(weak_interval, downbeat_interval)
    between = positions_between(weak_interval, downbeat_interval)
    pair.any? do |line|
      line.notes.any? { |note| between.include?(note.position) } &&
        [weak_interval, downbeat_interval].any? { |interval| leapt_into?(line, interval) }
    end
  end

  def leapt_into?(line, interval)
    note = line.note_at(interval.position)
    previous = line.note_preceding(interval.position)
    !!previous && HeadMusic::Analysis::MelodicInterval.new(previous, note).leap?
  end

  def pair
    [voice, companion]
  end

  # Each interval struck off the downbeat, by either voice, with the downbeat
  # interval after it.
  def interval_pairs
    pair_positions.reject(&:downbeat?).filter_map do |position|
      weak_interval = interval_with_companion(position)
      downbeat_interval = weak_interval && next_downbeat_interval(weak_interval)
      [weak_interval, downbeat_interval] if downbeat_interval
    end
  end

  def next_downbeat_interval(weak_interval)
    next_downbeat = bar_downbeats.detect { |position| position > weak_interval.position }
    interval_with_companion(next_downbeat) if next_downbeat
  end
end
