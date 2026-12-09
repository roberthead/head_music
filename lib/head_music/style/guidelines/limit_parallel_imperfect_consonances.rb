# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A run of thirds, or of sixths, or of tenths, between two voices. In two
# parts "in general" no more than three in a row (Salzer and Schachter, p. 17),
# and in three "the prohibition of more than three consecutive intervals of
# the same kind between any two parts must also be maintained" (p. 32):
# Example 1-72 is faulted for four tenths between its outer voices.
# Configurable via the `maximum:` option.
#
# An interval both voices hold or strike again is the same interval, not
# another.
class HeadMusic::Style::Guidelines::LimitParallelImperfectConsonances < HeadMusic::Style::Guideline
  strength :weak, because: "a fourth third or sixth in a row costs the voices their independence and breaks no law of consonance"
  scope :texture

  MAXIMUM = 3

  def self.template_values(config) = count_values(config.fetch(:maximum) { MAXIMUM })

  def marks
    long_runs.map { |run| HeadMusic::Style::Mark.for_all(run.flat_map(&:notes).uniq) }
  end

  private

  def maximum
    options.fetch(:maximum) { MAXIMUM }
  end

  def long_runs
    moving_intervals.chunk_while { |earlier, later| parallel?(earlier, later) }.select { |run| run.length > maximum }
  end

  def parallel?(earlier, later)
    earlier.number == later.number && [earlier, later].all? { |interval| interval.imperfect_consonance?(:two_part_harmony) }
  end

  # Each interval once, however long it is held or however often restruck.
  def moving_intervals
    harmonic_intervals.chunk_while { |earlier, later| earlier.pitches == later.pitches }.map(&:first)
  end
end
