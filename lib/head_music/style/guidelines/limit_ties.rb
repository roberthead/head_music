# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Tied notes in first species are "always an expedient rather than desirable in
# themselves. For they produce a static area in the line. The student should
# not tie more than two consecutive whole notes. And he should endeavor to use
# the ties not more than twice in the course of an exercise of average length"
# (Salzer and Schachter, p. 19). Configurable via the `maximum:` option.
#
# A pitch struck again is counted as a tie: the passage speaks of "tied (or
# repeated) notes" together, and the line stands as still.
class HeadMusic::Style::Guidelines::LimitTies < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::BarSpan

  strength :weak, because: "a third tie is an expedient taken once too often in a line that breaks no rule of consonance or motion"

  MAXIMUM = 2
  LONGEST_TONE_IN_BARS = 2
  HELD_VIOLATION_KEY = "guidelines.limit_ties.violations.held"

  def self.template_values(config) = count_values(config.fetch(:maximum) { MAXIMUM })

  def self.violation_keys(config = {})
    super + [HELD_VIOLATION_KEY]
  end

  def violation_key
    return self.class.violation_key if too_many?

    HELD_VIOLATION_KEY
  end

  def marks
    [too_many_mark, *long_tones.map { |tone| HeadMusic::Style::Mark.for_all(tone) }].compact
  end

  private

  def maximum
    options.fetch(:maximum) { MAXIMUM }
  end

  def too_many_mark
    HeadMusic::Style::Mark.for_all(tied_tones.flatten) if too_many?
  end

  def too_many?
    tied_tones.sum { |tone| bars_of(tone) - 1 } > maximum
  end

  def long_tones
    tied_tones.select { |tone| bars_of(tone) > LONGEST_TONE_IN_BARS }
  end

  def tied_tones
    @tied_tones ||= tones.select { |tone| bars_of(tone) > 1 }
  end

  # Each run of notes on one pitch with nothing between them: a tone held or
  # struck again.
  def tones
    notes.chunk_while { |earlier, later| earlier.pitch == later.pitch && earlier.next_position == later.position }
  end

  def bars_of(tone)
    final_bar_number_of(tone.last) - tone.first.position.bar_number + 1
  end
end
