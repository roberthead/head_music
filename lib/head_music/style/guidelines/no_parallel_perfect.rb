# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Base class for guidelines flagging parallel perfect consonances between
# consecutive harmonic intervals. Subclasses supply the set of harmonic
# intervals to analyze (e.g. downbeats or all syncopated positions), or the
# pairs of them to compare.
class HeadMusic::Style::Guidelines::NoParallelPerfect < HeadMusic::Style::Guideline
  def marks
    parallel_perfect_pairs.map do |pair|
      HeadMusic::Style::Mark.for_all(pair.flat_map(&:notes))
    end
  end

  private

  def analyzed_harmonic_intervals
    raise NotImplementedError
  end

  def interval_pairs
    analyzed_harmonic_intervals.each_cons(2)
  end

  def parallel_perfect_pairs
    interval_pairs.select do |first, second|
      first.perfect_consonance?(:two_part_harmony) &&
        second.perfect_consonance?(:two_part_harmony) &&
        same_simple_type?(first, second) &&
        !oblique?(first, second)
    end
  end

  # A tone held through both intervals has not moved, so the other voice's
  # leap of an octave against it is oblique motion and no parallel. A voice
  # that strikes its pitch again has not moved either.
  def oblique?(first, second)
    first.notes.any? { |note| second.notes.any? { |other| other.voice == note.voice && other.pitch == note.pitch } }
  end

  # A unison and an octave are one kind: "a progression from unison to octave
  # (or the reverse) should be avoided" as two octaves are (Salzer and
  # Schachter, p. 18, Example 1-39).
  def same_simple_type?(first, second)
    first.simple_steps == second.simple_steps
  end

  # An interval one of whose notes was struck earlier arises by oblique
  # motion, as every interval in syncopation does.
  def held_over?(interval)
    interval.notes.any? { |note| note.position < interval.position }
  end
end
