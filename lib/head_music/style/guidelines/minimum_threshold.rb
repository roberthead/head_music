# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Base class for guidelines that flag a voice for falling short of a minimum
# count. Subclasses supply the actual count being measured against the minimum.
class HeadMusic::Style::Guidelines::MinimumThreshold < HeadMusic::Style::Guideline
  def self.with(minimum, **options)
    super(**options, minimum: minimum)
  end

  def self.check_config(config)
    positive_integer(config[:minimum])
  end

  def self.template_values(config) = count_values(config.fetch(:minimum))

  private

  def minimum
    options.fetch(:minimum)
  end

  def actual_count
    raise NotImplementedError
  end

  def deficiency_mark
    return unless actual_count < minimum

    HeadMusic::Style::Mark.for_all(voice_events, fitness: actual_count.to_f / minimum)
  end
end
