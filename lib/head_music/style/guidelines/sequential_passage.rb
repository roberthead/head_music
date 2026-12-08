# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A passage in sequence, in either voice. For free counterpoint only: the
# species guides have the student avoid sequences (Salzer and Schachter,
# Counterpoint in Composition, pp. 9, 353).
class HeadMusic::Style::Guidelines::SequentialPassage < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::SettingsMatch

  scope :texture

  SETTING_NAMES = %i[statements offset kind transposition direction].freeze
  VIOLATIONS = %w[default short missed_direction missed_offset missed_kind missed_transposition].freeze

  def self.with(
    statements: HeadMusic::Style::Guideline::SequenceSettings::DEFAULT_STATEMENTS,
    offset: nil, kind: nil, transposition: nil, direction: nil, **options
  )
    asked = settings(statements: statements, offset: offset, kind: kind, transposition: transposition, direction: direction)
    super(**asked.to_h, **options)
  end

  def self.settings(**options)
    HeadMusic::Style::Guideline::SequenceSettings.new(**options)
  end

  def marks
    return [] if score == 1

    HeadMusic::Style::Mark.for_all(marked_notes, fitness: score)
  end

  private

  # Three ways to fail: no sequence, one with too few statements, and one
  # that does not move as the settings ask, which names the setting it
  # misses furthest.
  def violation
    return "default" unless sequence
    return "short" if settings.statements_fit(sequence) < 1

    "missed_#{settings.furthest_miss(sequence)}"
  end

  def score
    sequence ? settings.fit(sequence) : 0
  end

  def sequence
    return @sequence if defined?(@sequence)

    @sequence = sequences.max_by { |candidate| settings.fit(candidate) }
  end

  def sequences
    finder = HeadMusic::Analysis::SequenceFinder.new(flow)
    pair.flat_map { |part| finder.in(part) }
  end

  # The notes of both voices from where the sequence begins to where it ends.
  def marked_notes
    sounding = pair.flat_map(&:notes)
    return sounding unless sequence

    sounding.select { |note| note.position >= sequence.position && note.position < sequence.end_position }
  end

  # Read in the order of the flow's voices, so both voices grade the same one.
  def pair
    @pair ||= flow.voices & [voice, companion]
  end
end
