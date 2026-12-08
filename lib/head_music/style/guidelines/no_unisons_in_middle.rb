# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline
class HeadMusic::Style::Guidelines::NoUnisonsInMiddle < HeadMusic::Style::Guideline
  scope :texture

  def marks
    middle_unisons.map { |interval| HeadMusic::Style::Mark.for_all(interval.notes) }
  end

  private

  def middle_unisons
    Array(harmonic_intervals[1..-2]).select { |interval| interval.perfect_consonance? && interval.unison? }
  end
end
