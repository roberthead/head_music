module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # What an exercise may ask of a sequence, and how nearly a sequence gives
  # it. offset:, kind:, and transposition: are read as ImitationSettings
  # reads them; statements: is the least number of statements, the model
  # among them, and direction: is :ascending or :descending.
  class SequenceSettings
    DEFAULT_STATEMENTS = 3
    SMALLEST_STATEMENTS = 2
    DIRECTIONS = %i[ascending descending].freeze
    KINDS = %i[real free].freeze

    attr_reader :statements, :direction

    delegate :offset, :kind, :transposition, to: :@shared

    def initialize(statements: DEFAULT_STATEMENTS, direction: nil, offset: nil, kind: nil, transposition: nil)
      @statements = normalized_statements(statements)
      @direction = HeadMusic::Style::Guideline::ImitationSettings.choice(:direction, direction, DIRECTIONS)
      kind = HeadMusic::Style::Guideline::ImitationSettings.choice(:kind, kind, KINDS)
      @shared = HeadMusic::Style::Guideline::ImitationSettings.new(offset: offset, kind: kind, transposition: transposition)
    end

    def to_h
      {statements: statements, offset: offset, kind: kind, transposition: transposition, direction: direction}
    end

    def fit(sequence)
      statements_fit(sequence) * direction_fit(sequence) * @shared.fit(sequence)
    end

    # The setting missed furthest other than the number of statements.
    def furthest_miss(sequence)
      {direction: direction_fit(sequence), **@shared.fits(sequence)}.min_by(&:last).first
    end

    # A statement counts for as much as it matches the model, so a loose or
    # shortened one costs credit only when the count falls short.
    def statements_fit(sequence)
      [sequence.statements.sum(&:match) / statements, 1].min
    end

    private

    def normalized_statements(value)
      return value if value.is_a?(Integer) && value >= SMALLEST_STATEMENTS

      raise ArgumentError, "statements: must be an Integer of at least #{SMALLEST_STATEMENTS}"
    end

    def direction_fit(sequence)
      (direction.nil? || direction == sequence.step_direction) ? 1 : HeadMusic::PENALTY_FACTOR
    end
  end
end
