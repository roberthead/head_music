# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Flags a melody with more than the allowed number of notes.
# Configure the threshold with the factory, e.g. MaximumNotes.with(14).
class HeadMusic::Style::Guidelines::MaximumNotes < HeadMusic::Style::Guideline
  def self.with(maximum, **options)
    super(**options, maximum: maximum)
  end

  def self.check_config(config)
    positive_integer(config[:maximum])
  end

  def marks
    HeadMusic::Style::Mark.for_each(notes[maximum..]) if overage.positive?
  end

  def self.template_values(config) = count_values(config.fetch(:maximum))

  protected

  # Score by the rate of overage notes rather than the raw count,
  # so fitness is invariant to melody length.
  def fitness_denominator
    notes.length
  end

  private

  def maximum
    options.fetch(:maximum)
  end

  def overage
    [notes.length - maximum, 0].max
  end
end
