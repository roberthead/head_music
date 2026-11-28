# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline. A unison held over the bar line is not marked:
# unisons "are permitted on the first beat only through suspension" (Salzer
# and Schachter, p. 106).
class HeadMusic::Style::Guidelines::NoStrongBeatUnisons < HeadMusic::Style::Guideline
  def marks
    interior_downbeat_unisons.map do |interval|
      HeadMusic::Style::Mark.for_all(interval.notes)
    end
  end

  private

  def interior_downbeat_unisons
    interior_downbeat_intervals.select { |interval| interval.perfect_consonance? && interval.unison? && struck?(interval) }
  end

  def struck?(interval)
    interval.notes.all? { |note| note.position == interval.position }
  end

  def interior_downbeat_intervals
    return [] if downbeat_harmonic_intervals.length < 3

    downbeat_harmonic_intervals[1..-2]
  end
end
