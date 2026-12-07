# A module for musical content
module HeadMusic::Content; end

# A position is a moment in time within the rhythmic framework of a flow.
#
# The coordinate itself is a HeadMusic::Time::MusicalPosition; this class is the
# binding to a flow that makes meter lookup possible. Time stays pure and
# flow-unaware, and there is one set of rollover rules rather than two.
#
# A position is **immutable**: it is normalized once at construction and then
# frozen, along with the value inside it. Positions are sort keys -- Voice#place
# binary-searches over them -- and a mutable sort key is a wrong-note bug that
# raises nothing.
class HeadMusic::Content::Position
  include HeadMusic::Content::Inspection
  include Comparable

  attr_reader :flow

  delegate :count, :tick, :subtick, :to_a, to: :value
  delegate :to_s, to: :code

  def initialize(flow, code_or_bar, count = nil, tick = nil, subtick = nil)
    @flow = flow
    @value = self.class.value_for(code_or_bar, count, tick, subtick)
    normalize
    @value.freeze
    freeze
  end

  # A position as given, or one in the flow from a code for one.
  def self.get(flow, position)
    position.is_a?(self) ? position : new(flow, position)
  end

  # A position in the flow, from one of its positions or a code for one.
  def self.for_flow(flow, position)
    position = get(flow, position)
    raise ArgumentError, "position belongs to a different flow" unless position.flow.equal?(flow)

    position
  end

  # @return [HeadMusic::Time::MusicalPosition] the coordinate, unbound
  def self.value_for(code_or_bar, count, tick, subtick)
    if code_or_bar.is_a?(String) && code_or_bar =~ /\D/
      HeadMusic::Time::MusicalPosition.parse(code_or_bar)
    else
      HeadMusic::Time::MusicalPosition.new(code_or_bar, count || 1, tick || 0, subtick || 0)
    end
  end

  def bar_number
    value.bar
  end

  def meter
    flow.meter_at(bar_number)
  end

  # Subticks are emitted only when there are any, so the everyday
  # "bar:count:tick" form is unchanged and stays parseable.
  def code
    base = format("%d:%d:%03d", bar_number, count, tick)
    subtick.zero? ? base : format("%s:%03d", base, subtick)
  end

  def within_voice_event?(voice_event)
    voice_event.position <= self && voice_event.next_position > self
  end

  # The flow deliberately takes no part in comparison. Positions in different
  # flows have always compared equal here, and Voice#voice_event_at guards with
  # exactly that comparison -- narrowing it would silently change note lookup.
  def <=>(other)
    other = self.class.new(flow, other) if other.is_a?(String) && other =~ /\D/
    return value <=> other.value if other.is_a?(self.class)

    to_a <=> other.to_a
  end

  def eql?(other)
    other.is_a?(self.class) && to_a == other.to_a
  end

  def hash
    to_a.hash
  end

  def strength
    meter.beat_strength(count, tick: tick)
  end

  def strong?
    strength >= 80
  end

  def weak?
    !strong?
  end

  # Adds a rhythmic duration's subticks, so a length finer than a tick, such as
  # a dotted 256th's, carries rather than being dropped.
  def +(other)
    other = HeadMusic::Rudiment::RhythmicDuration.get(other) if [HeadMusic::Rudiment::RhythmicUnit, Symbol, String].include?(other.class)
    advance(subticks: other.subticks)
  end

  def advance(subticks:)
    self.class.new(flow, bar_number, count, tick, subtick + subticks)
  end

  def start_of_next_bar
    self.class.new(flow, bar_number + 1, 1, 0)
  end

  def downbeat?
    [count, tick, subtick] == [1, 0, 0]
  end

  def strong_beats_in_bar
    meter.strong_counts.map { |beat| self.class.new(flow, bar_number, beat, 0) }
  end

  # Later in its bar, or else the next bar's downbeat.
  def next_strong_beat
    strong_beats_in_bar.detect { |beat| beat > self } || start_of_next_bar
  end

  # Music ending exactly at a barline ends in the bar before it.
  def ending_bar_number
    downbeat? ? bar_number - 1 : bar_number
  end

  # As a fraction of a whole note from the downbeat.
  def offset_in_bar
    ticks = tick + Rational(subtick, HeadMusic::Time::SUBTICKS_PER_TICK)
    (count - 1 + ticks / meter.ticks_per_count) / meter.bottom_number
  end

  protected

  attr_reader :value

  private

  # Normalizing a flow-bound position is not one carry but two jobs, because
  # the bars it crosses need not share a meter.
  #
  # The radix carry -- subticks into ticks, ticks into counts -- is made
  # under a single meter, which is right, because those ratios are read from
  # the bar the position starts in. But carrying counts into bars with a
  # single divmod would silently assume every bar it crosses has the same
  # number of counts. So the bar carry is walked here one bar at a time,
  # asking the flow for each bar's meter as it goes.
  #
  # And the counts are the *origin* bar's, so the walk stops at the first bar
  # with a different count unit and restates what is left there as ticks,
  # which every meter shares, to be carried again under that bar's meter,
  # until it lands in a bar it was carried under. One instant then has one
  # spelling, which is what equality and hashing depend on.
  def normalize
    loop do
      origin_bar = value.bar
      bar = origin_bar
      meter = flow.meter_at(bar)
      unit = meter.ticks_per_count
      counts, tick, subtick = carried_counts(unit)
      while counts > meter.counts_per_bar && meter.ticks_per_count == unit
        counts -= meter.counts_per_bar
        bar += 1
        meter = flow.meter_at(bar)
      end
      @value = if meter.ticks_per_count == unit
        HeadMusic::Time::MusicalPosition.new(bar, counts, tick, subtick)
      else
        HeadMusic::Time::MusicalPosition.new(bar, 1, (counts - 1) * unit + tick, subtick)
      end
      break if bar == origin_bar
    end
  end

  # The count the subticks and ticks carry up to, which may be more than a bar
  # holds, so that the walk above decides which bar this lands in.
  def carried_counts(ticks_per_count)
    ticks, subtick = value.subtick.divmod(HeadMusic::Time::SUBTICKS_PER_TICK)
    counts, tick = (value.tick + ticks).divmod(ticks_per_count)
    [value.count + counts, tick, subtick]
  end
end

# In Logic Pro X, the 'beat' is determined by the denominator, even if compound.
# Logic then divides the beat into 'divisions' that are a sixteenth in length.
# Each division is then divided into 240 ticks (960 PPQN / 4 sixteenths-per-quarter = 240 ticks per sixteenth note)

# Tempo specifies the beat unit, usually the traditional beat unit in the case of compound meters,
# so 6/8 would specify [dotted-quarter] = 132 (or whatever).
