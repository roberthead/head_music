# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Marks each statement of a voice's sequence past the third.
class HeadMusic::Style::Guidelines::AvoidOverlongSequences < HeadMusic::Style::Guideline
  # "Too many consecutive appearances of a pattern in a sequence make for a
  # monotonous and over-obvious effect. As a rule, three may be considered a
  # safe limit" (Kennan, Counterpoint, 3rd ed., p. 16). The appearances
  # include the model.
  LIMIT = 3

  def marks
    HeadMusic::Analysis::SequenceFinder.new(flow).in(voice).flat_map do |sequence|
      sequence.statements.drop(LIMIT).map { |statement| HeadMusic::Style::Mark.for_all(statement.notes) }
    end
  end
end
