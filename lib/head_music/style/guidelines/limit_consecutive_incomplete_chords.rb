# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A run of incomplete chords, each a tripled tone or an interval with a tone
# doubled. They "give a rather thin, empty impression", and "no more than two
# such chords in immediate succession is a good rule of thumb" (Salzer and
# Schachter, p. 28). Configurable via the `maximum:` option.
class HeadMusic::Style::Guidelines::LimitConsecutiveIncompleteChords < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  strength :weak, because: "the limit is a rule of thumb; the melodic integrity of the voices may ask for a thinner sound"
  scope :flow

  MAXIMUM = 2

  def self.template_values(config) = count_values(config.fetch(:maximum) { MAXIMUM })

  def marks
    long_runs.map { |run| mark_chords(run) }
  end

  private

  def maximum
    options.fetch(:maximum) { MAXIMUM }
  end

  def long_runs
    chords.chunk_while { |earlier, later| !earlier.complete? && !later.complete? }
      .select { |run| run.length > maximum }
  end
end
