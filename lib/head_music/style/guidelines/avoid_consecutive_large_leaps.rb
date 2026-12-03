# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Marks two large leaps in a row in the same direction.
#
# "Even when they fit into the same implied harmony, two large leaps (say of a
# 6th or more each) in the same direction should be avoided, since they would
# tend to take the line too far in one direction too suddenly, and would bring
# about a lack of melodic balance" (Kennan, Counterpoint, 3rd ed., p. 14).
class HeadMusic::Style::Guidelines::AvoidConsecutiveLargeLeaps < HeadMusic::Style::Guideline
  SMALLEST_LARGE_LEAP = 6

  def marks
    unbroken_triples.select { |triple| large_leaps_one_way?(triple) }
      .map { |triple| HeadMusic::Style::Mark.for_all(triple) }
  end

  private

  def unbroken_triples
    notes.each_cons(3).select do |first, second, third|
      phrases.following(first).equal?(second) && phrases.following(second).equal?(third)
    end
  end

  def phrases
    @phrases ||= HeadMusic::Style::Guideline::Phrases.new(notes)
  end

  def large_leaps_one_way?(triple)
    leaps = triple.each_cons(2).map { |pair| HeadMusic::Analysis::MelodicInterval.new(*pair) }
    leaps.all? { |leap| leap.number >= SMALLEST_LARGE_LEAP } && leaps.map(&:direction).uniq.one?
  end
end
