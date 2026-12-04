# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Both voices moving the same way into a unison, fifth, or octave on a strong
# beat. "As a rule, the unison, 5th, and octave should not be approached by
# similar motion in two-voice counterpoint ... because of the emphasis that
# such motion gives to the perfect interval. ... However, the approach to the
# octave shown in d, with the strong root movement in the lower voice, is
# good; it is seen frequently in cadences" (Kennan, p. 20, Example 4): there
# the upper voice steps while the lower leaps a perfect fourth or fifth. The
# same approach to a unison is taken with it, the voices closing on one note.
#
# A voice that holds or repeats its pitch has not moved, and nothing is
# approached across a rest. Parallel motion from the same perfect interval is
# left to the rule against parallels.
class HeadMusic::Style::Guidelines::AvoidDirectPerfectConsonances < HeadMusic::Style::Guideline
  strength :weak, because: "Kennan labels the direct unison, fifth, and octave weak, and gives the rule only as a rule"

  PERFECT_NUMBERS = [1, 5, 8].freeze
  ROOT_LEAPS = [4, 5].freeze
  SIMILAR = [[1, 1], [-1, -1]].freeze

  def marks
    return [] unless cantus_firmus

    direct_approaches.map { |approach| HeadMusic::Style::Mark.for_all(approach.flatten) }
  end

  private

  def direct_approaches
    strong_arrivals.filter_map { |note| approach_to(note.position) }.select { |approach| direct?(approach) }
  end

  def strong_arrivals
    notes.select { |note| note.position.strong? }
  end

  # The lower voice's move and the upper's, each a departure and an arrival,
  # or nil where either voice strikes nothing there or enters after a rest.
  def approach_to(position)
    moves = [voice, cantus_firmus].map { |line| move_into(line, position) }
    moves.sort_by { |move| move.reverse.map(&:pitch) } if moves.all?
  end

  def move_into(line, position)
    arrival = line.note_at(position)
    return unless arrival && arrival.position == position

    departure = phrases_of(line).preceding(arrival)
    [departure, arrival] if departure
  end

  def direct?(approach)
    similar?(approach) && perfect?(approach.map(&:last)) && !parallel?(approach) && !cadential?(approach)
  end

  def similar?(approach)
    SIMILAR.include?(approach.map { |departure, arrival| arrival.pitch <=> departure.pitch })
  end

  def parallel?(approach)
    left = approach.map(&:first)
    perfect?(left) && interval_between(left).simple_number == interval_between(approach.map(&:last)).simple_number
  end

  def cadential?(approach)
    lower, upper = approach.map { |move| HeadMusic::Analysis::MelodicInterval.new(*move) }
    whole_or_half_step?(upper) && root_leap?(lower) && interval_between(approach.map(&:last)).simple_number != 5
  end

  # An augmented second is written as a step and heard as a leap.
  def whole_or_half_step?(move)
    move.step? && (move.diatonic_interval.major? || move.diatonic_interval.minor?)
  end

  # A tritone is no root movement.
  def root_leap?(move)
    ROOT_LEAPS.include?(move.number) && move.diatonic_interval.perfect?
  end

  def perfect?(sounding)
    interval = interval_between(sounding)
    PERFECT_NUMBERS.include?(interval.simple_number) && interval.perfect?
  end

  def interval_between(sounding)
    HeadMusic::Analysis::DiatonicInterval.new(*sounding.map(&:pitch).sort)
  end

  def phrases_of(line)
    @phrases ||= {}
    @phrases[line] ||= HeadMusic::Style::Guideline::Phrases.new(line.notes)
  end
end
