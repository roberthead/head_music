# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline
class HeadMusic::Style::Guidelines::PrepareOctaveLeaps < HeadMusic::Style::Guideline
  strength :weak, because: "an unprepared octave is awkward rather than wrong; LimitOctaveLeaps already governs how many there may be"

  def marks
    (external_entries + external_exits + octave_ending).map { |trouble_spot| HeadMusic::Style::Mark.for_all(trouble_spot) }
  end

  private

  def external_entries
    external_leaps { |first, second| second.octave? && !second.spans?(first.pitches.first) }
  end

  def external_exits
    external_leaps { |first, second| first.octave? && !first.spans?(second.pitches.last) }
  end

  # Adjacent melodic-interval pairs whose octave leap is approached or left from
  # outside the span, as decided by the given predicate.
  def external_leaps
    melodic_note_pairs.each_cons(2).filter_map do |pair|
      first, second = *pair
      pair.map(&:notes).flatten.uniq if yield(first, second)
    end
  end

  def octave_ending
    last_pair = melodic_note_pairs.last
    last_pair&.octave? ? [last_pair.notes] : []
  end
end
