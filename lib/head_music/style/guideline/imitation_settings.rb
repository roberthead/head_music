module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # What an exercise may ask of an imitation, and how nearly an imitation
  # gives it:
  #
  # offset: the delay between the two entries, a number of bars (1, 0.5) or a
  #   rhythmic duration ("half", :dotted_half)
  # kind: :real (the leader's intervals copied exactly, by semitones as well
  #   as by steps), :tonal (an answer at the fifth whose head answers the
  #   dominant with the tonic), or :free (any kind, said outright)
  # transposition: the interval of imitation, or a list of them, each a
  #   number from 1 to 8, an interval, or an interval name. Compared by
  #   the level answered at, so a twelfth above and a fourth below are both
  #   the fifth, and a fifth below is the fourth.
  # changes: how the follower restates the passage, a list from :inversion,
  #   :augmentation, and :diminution; an empty list asks for it unchanged
  #
  # A setting left nil accepts anything.
  class ImitationSettings
    KINDS = %i[real tonal free].freeze
    CHANGES = %i[inversion augmentation diminution].freeze
    SIMPLE_NUMBERS = (1..8)
    STEPS_PER_OCTAVE = 7

    attr_reader :offset, :kind, :transposition, :changes

    # One of the allowed names as a Symbol, or nil for any.
    def self.choice(setting, value, allowed)
      return value if value.nil?
      return value.to_sym if allowed.include?(value.to_s.to_sym)

      raise ArgumentError, "#{setting}: #{value.inspect} is not one of #{allowed.join(", ")}"
    end

    def initialize(offset: nil, kind: nil, transposition: nil, changes: nil)
      @offset = normalized_offset(offset)
      @kind = self.class.choice(:kind, kind, KINDS)
      @transposition = normalized_transposition(transposition)
      @changes = normalized_changes(changes)
    end

    def to_h
      {offset: offset, kind: kind, transposition: transposition, changes: changes}
    end

    # 1 when the imitation gives everything asked for, and less in
    # proportion to how far it misses.
    def fit(imitation)
      fits(imitation).values.reduce(:*)
    end

    def fits(imitation)
      {
        offset: offset_fit(imitation), kind: kind_fit(imitation),
        transposition: transposition_fit(imitation), changes: changes_fit(imitation)
      }
    end

    # The setting missed furthest, the first of them where two miss alike.
    def furthest_miss(imitation)
      fits(imitation).min_by(&:last).first
    end

    private

    def normalized_offset(value)
      return value if value.nil?
      return positive_bars(value) if value.is_a?(Numeric)

      HeadMusic::Rudiment::RhythmicDuration.get(value) ||
        raise(ArgumentError, "offset: #{value.inspect} is neither a number of bars nor a rhythmic duration")
    end

    def positive_bars(value)
      unless value.real? && value.finite? && value.positive?
        raise ArgumentError, "offset: must be a finite number greater than zero, got #{value.inspect}"
      end

      value.to_r
    end

    def normalized_transposition(value)
      return value if value.nil?
      raise ArgumentError, "transposition: needs at least one interval, or nil for any" if Array(value).empty?

      Array(value).map { |entry| simple_number(entry) }.uniq.sort.freeze
    end

    def normalized_changes(value)
      return value if value.nil?

      Array(value).map { |change| self.class.choice(:changes, change, CHANGES) }.uniq.sort.freeze
    end

    def simple_number(entry)
      number =
        case entry
        when Integer then entry
        when HeadMusic::Analysis::DiatonicInterval then entry.simple_number
        when String, Symbol then named_interval(entry)&.simple_number
        end
      return number if SIMPLE_NUMBERS.cover?(number)

      raise ArgumentError, "transposition: #{entry.inspect} is not an interval number from 1 to 8, an interval, or an interval name"
    end

    # The interval parser answers some interval for most words (a fourth for
    # "fifth") and fails inside itself on the rest, so a name counts only
    # when the interval it yields has that name.
    def named_interval(entry)
      name = entry.to_s.tr("_", " ")
      interval = HeadMusic::Analysis::DiatonicInterval.get(name)
      interval if [interval.name, interval.shorthand].include?(name)
    rescue NoMethodError
      nil
    end

    # The smaller delay over the larger, so half the delay asked for and
    # twice it miss alike.
    def offset_fit(imitation)
      return 1 if offset.nil?

      actual, wanted = offset.is_a?(Rational) ? [imitation.delay_in_bars, offset] : [imitation.delay, offset.fraction]
      [actual, wanted].min.fdiv([actual, wanted].max)
    end

    def kind_fit(imitation)
      case kind
      when :real then imitation.exact_match
      when :tonal then (imitation.kind == :tonal) ? 1 : HeadMusic::PENALTY_FACTOR
      else 1
      end
    end

    # A penalty factor for each change made that was not asked for, and for
    # each asked for and not made.
    def changes_fit(imitation)
      return 1 if changes.nil?

      made = imitation.changes
      HeadMusic::PENALTY_FACTOR**((made - changes) + (changes - made)).length
    end

    def transposition_fit(imitation)
      number = imitation.transposition_number
      return 1 if transposition.nil? || transposition.include?(number)

      HeadMusic::PENALTY_FACTOR**transposition.map { |listed| steps_between(number, listed) }.min
    end

    # Counted around the octave, so a seventh is a step from an octave. An
    # octave where only the unison was asked for is a step away too.
    def steps_between(number, listed)
      distance = (number - listed) % STEPS_PER_OCTAVE
      [distance, STEPS_PER_OCTAVE - distance].min.clamp(1..)
    end
  end
end
