# frozen_string_literal: true

module HeadMusic
  module Time
    # Representation of a musical position in bars:beats:ticks:subticks notation
    #
    # A MusicalPosition represents a point in musical time using a hierarchical
    # structure:
    # - bar: the measure number (1-indexed)
    # - count: the count within the bar (1-indexed)
    # - tick: subdivision of a beat (0-indexed, 960 ticks per quarter note)
    # - subtick: finest resolution (0-indexed, 240 subticks per tick)
    #
    # The position can be normalized according to a meter, which handles
    # overflow by carrying excess values to higher levels (e.g., excess ticks
    # become beats, excess beats become bars).
    #
    # @example Creating a position at bar 1, beat 1
    #   position = HeadMusic::Time::MusicalPosition.new
    #   position.to_s # => "1:1:0:0"
    #
    # @example Parsing from a string
    #   position = HeadMusic::Time::MusicalPosition.parse("2:3:480:0")
    #   position.bar # => 2
    #   position.count # => 3
    #
    # @example Normalizing with overflow
    #   meter = HeadMusic::Rudiment::Meter.get("4/4")
    #   position = HeadMusic::Time::MusicalPosition.new(1, 1, 960, 0)
    #   position.normalize!(meter)
    #   position.to_s # => "1:2:0:0" (ticks carried into beats)
    #
    # @example Comparing positions
    #   pos1 = HeadMusic::Time::MusicalPosition.new(1, 1, 0, 0)
    #   pos2 = HeadMusic::Time::MusicalPosition.new(1, 2, 0, 0)
    #   meter = HeadMusic::Rudiment::Meter.get("4/4")
    #   pos1.normalize!(meter)
    #   pos2.normalize!(meter)
    #   pos1 < pos2 # => true
    class MusicalPosition
      include Comparable
      include RadixCarry

      # @return [Integer] the bar (measure) number (1-indexed)
      attr_reader :bar

      # @return [Integer] the count within the bar (1-indexed)
      #
      # A count, not a beat: Meter distinguishes the two, and in 6/8 there are
      # two beats and six counts. A position addresses the latter.
      attr_reader :count

      # @return [Integer] the tick within the beat (0-indexed)
      attr_reader :tick

      # @return [Integer] the subtick within the tick (0-indexed)
      attr_reader :subtick

      # Default starting bar number
      DEFAULT_FIRST_BAR = 1

      # First count in a bar
      FIRST_COUNT = 1

      # First tick in a beat
      FIRST_TICK = 0

      # First subtick in a tick
      FIRST_SUBTICK = 0

      # A flow-bound position, or any other with the same coordinates, as a
      # MusicalPosition.
      def self.of(position)
        position.is_a?(self) ? position : new(*position.to_a)
      end

      # Parse a position from a string representation
      #
      # @param identifier [String] position in "bar:count:tick:subtick" format
      # @return [MusicalPosition] the parsed position
      # @example
      #   MusicalPosition.parse("2:3:480:120")
      def self.parse(identifier)
        new(*identifier.scan(/\d+/)[0..3])
      end

      # Create a new musical position
      #
      # @param bar [Integer, String] the bar number (default: 1)
      # @param count [Integer, String] the count number (default: 1)
      # @param tick [Integer, String] the tick number (default: 0)
      # @param subtick [Integer, String] the subtick number (default: 0)
      def initialize(
        bar = DEFAULT_FIRST_BAR,
        count = FIRST_COUNT,
        tick = FIRST_TICK,
        subtick = FIRST_SUBTICK
      )
        @bar = bar.to_i
        @count = count.to_i
        @tick = tick.to_i
        @subtick = subtick.to_i
      end

      # Convert position to array format
      #
      # @return [Array<Integer>] [bar, count, tick, subtick]
      def to_a
        [bar, count, tick, subtick]
      end

      # Convert position to string format
      #
      # @return [String] position in "bar:count:tick:subtick" format
      def to_s
        "#{bar}:#{count}:#{tick}:#{subtick}"
      end

      # Normalize the position according to a meter, handling overflow
      #
      # This method modifies the position in place, carrying excess values
      # from lower levels to higher levels (subticks → ticks → beats → bars).
      # Also handles negative values by borrowing from higher levels.
      #
      # @param meter [HeadMusic::Rudiment::Meter, nil] the meter to use for normalization
      # @return [self] returns self for method chaining
      # @example
      #   meter = HeadMusic::Rudiment::Meter.get("4/4")
      #   position = MusicalPosition.new(1, 1, 960, 240)
      #   position.normalize!(meter) # => "1:2:1:0"
      def normalize!(meter)
        return self unless meter

        # Carry overflow (and borrow underflow) up through each level.
        # divmod handles both in-range and out-of-range values uniformly.
        @tick += carry(:subtick, HeadMusic::Time::SUBTICKS_PER_TICK)
        @count += carry(:tick, meter.ticks_per_count)
        @bar += carry(:count, meter.counts_per_bar, first: FIRST_COUNT)

        self
      end

      # Compare this position to another
      #
      # Positions compare lexically on [bar, count, tick, subtick]. Elapsed
      # time is deliberately not consulted: a position is a coordinate, and
      # converting it to a duration requires the meter of every intervening
      # bar, which only a meter map knows. Ordering two normalized positions
      # needs no such knowledge.
      #
      # @param other [MusicalPosition] another position to compare
      # @return [Integer] -1 if less than, 0 if equal, 1 if greater than
      def <=>(other)
        return to_a <=> other.to_a unless other.is_a?(MusicalPosition)

        (bar <=> other.bar).nonzero? ||
          (count <=> other.count).nonzero? ||
          (tick <=> other.tick).nonzero? ||
          (subtick <=> other.subtick)
      end

      # @return [Integer] a hash over the position's components
      def hash
        to_a.hash
      end

      # @param other [Object] the object to compare
      # @return [Boolean] true when other is a position with the same components
      def eql?(other)
        other.is_a?(self.class) && to_a == other.to_a
      end
    end
  end
end
