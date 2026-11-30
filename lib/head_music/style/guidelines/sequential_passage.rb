# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A passage in sequence: a pattern restated at once at a new pitch level.
# Either voice may carry it, and both are marked alike. Of the sequences in
# the two voices the one that best fits the settings is graded.
#
# For free counterpoint only: the species guides have the student avoid
# sequences (Salzer and Schachter, Counterpoint in Composition, pp. 9, 353).
#
# Configured with statements:, offset:, kind:, transposition:, and
# direction:, as SequenceSettings reads them.
class HeadMusic::Style::Guidelines::SequentialPassage < HeadMusic::Style::Guideline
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

  def self.violation_keys(_config = {})
    VIOLATIONS.map { |violation| "guidelines.#{template_key}.violations.#{violation}" }
  end

  def self.template_values(_config) = {}

  def marks
    return [] if score == 1

    HeadMusic::Style::Mark.for_all(marked_notes, fitness: score)
  end

  # Three ways to fail: no sequence, one with too few statements, and one
  # that does not move as the settings ask, which names the setting it
  # misses furthest.
  def violation_key
    "guidelines.#{self.class.template_key}.violations.#{violation}"
  end

  private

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

  # Read in the order of the flow's voices, so both voices grade the same one.
  def sequences
    finder = HeadMusic::Analysis::SequenceFinder.new(flow)
    (flow.voices & [voice, cantus_firmus]).flat_map { |part| finder.in(part) }
  end

  def settings
    @settings ||= self.class.settings(**options.slice(*SETTING_NAMES))
  end

  # The sequence in its own voice, and in the other voice the notes under it.
  def marked_notes
    return notes unless sequence

    under = notes.select { |note| note.position >= sequence.position && note.position < sequence.end_position }
    under.empty? ? notes : under
  end
end
