# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Marks each statement of a voice's sequence past the limit.
class HeadMusic::Style::Guidelines::AvoidOverlongSequences < HeadMusic::Style::Guideline
  # "Too many consecutive appearances of a pattern in a sequence make for a
  # monotonous and over-obvious effect. As a rule, three may be considered a
  # safe limit" (Kennan, Counterpoint, 3rd ed., p. 16). The appearances
  # include the model.
  DEFAULT_LIMIT = 3
  SMALLEST_LIMIT = 2

  def self.with(limit: DEFAULT_LIMIT, **options)
    return super if limit.is_a?(Integer) && limit >= SMALLEST_LIMIT

    raise ArgumentError, "limit: must be an Integer of at least #{SMALLEST_LIMIT}"
  end

  def self.template_values(config)
    {number: HeadMusic::Style::Template.number_word(config.fetch(:limit, DEFAULT_LIMIT))}
  end

  def marks
    HeadMusic::Analysis::SequenceFinder.new(flow).in(voice).flat_map do |sequence|
      sequence.statements.drop(limit).map { |statement| HeadMusic::Style::Mark.for_all(statement.notes) }
    end
  end

  private

  def limit
    options.fetch(:limit, DEFAULT_LIMIT)
  end
end
