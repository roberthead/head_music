# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline. The same fifth or octave on successive downbeats is
# judged by what separates the two, as Salzer and Schachter give it species by
# species (pp. 41, 64, 84, and 106).
class HeadMusic::Style::Guidelines::NoParallelPerfectOnDownbeats < HeadMusic::Style::Guidelines::NoParallelPerfect
  SEPARATING_ATTACKS = 2

  private

  def analyzed_harmonic_intervals
    downbeat_harmonic_intervals
  end

  def parallel_perfect_pairs
    pairs = super
    pairs.select.with_index do |pair, index|
      third_in_a_row?(pairs, index) ? !fifth_from_a_sixth?(pair.last) : !separated?(*pair)
    end
  end

  def separated?(first, second)
    held_over?(second) || attacks_late_in_bar(first.position) >= SEPARATING_ATTACKS
  end

  # "No more than two consecutive downbeats should contain the same perfect
  # interval" (pp. 64-65).
  def third_in_a_row?(pairs, index)
    index.positive? && pairs[index - 1].last.equal?(pairs[index].first)
  end

  # In syncopation only the 5-6 and 6-5 progressions, which move by step, "may
  # properly appear in a series of three" (p. 84): a fifth whose held tone was
  # struck as a sixth, by step.
  def fifth_from_a_sixth?(interval)
    held = interval.notes.detect { |note| note.position < interval.position }
    return false unless held && interval.simple_number == 5

    previous = held.voice.note_preceding(held.position)
    !!previous && interval_with_cantus(held.position)&.simple_number == 6 &&
      HeadMusic::Analysis::MelodicInterval.new(previous, held).step?
  end

  # The notes struck in the second half of the bar, in either voice.
  def attacks_late_in_bar(downbeat)
    pair_positions.count { |position| position >= midpoint_of(downbeat) && position < downbeat.start_of_next_bar }
  end

  def midpoint_of(downbeat)
    meter = downbeat.meter
    HeadMusic::Content::Position.new(flow, downbeat.bar_number, 1, meter.counts_per_bar * meter.ticks_per_count / 2)
  end
end
