# A module for music rudiments
module HeadMusic::Rudiment; end

# Meter is the rhythmic size of a measure, such as 4/4 or 6/8
class HeadMusic::Rudiment::Meter < HeadMusic::Rudiment::Base
  attr_reader :top_number, :bottom_number, :symbol

  NAMED = {
    common_time: "4/4",
    cut_time: "2/2"
  }.freeze

  SYMBOLS = {
    common: :common_time,
    cut: :cut_time
  }.freeze

  # A meter passes through unchanged, so one written with a symbol keeps it.
  def self.get(identifier)
    return identifier if identifier.is_a?(self)

    identifier = identifier.to_s
    hash_key = HeadMusic::Utilities::HashKey.for(identifier)
    time_signature_string = NAMED[hash_key] || identifier
    fetch_or_register(hash_key, *time_signature_string.split("/"), SYMBOLS.key(hash_key))
  end

  def self.for_symbol(symbol)
    get(symbol_name(symbol))
  end

  def self.symbol_name(symbol)
    SYMBOLS[symbol.to_s.to_sym] ||
      raise(ArgumentError, "unknown meter symbol #{symbol.inspect}, expected one of #{SYMBOLS.keys.inspect}")
  end

  def self.default
    get("4/4")
  end

  def self.common_time
    get(:common_time)
  end

  def self.cut_time
    get(:cut_time)
  end

  def initialize(top_number, bottom_number, symbol = nil)
    @top_number = top_number.to_i
    @bottom_number = bottom_number.to_i
    @symbol = symbol&.to_sym
    ensure_symbol_matches!
  end

  def simple?
    !compound?
  end

  def compound?
    top_number > 3 && (top_number % 3).zero?
  end

  def duple?
    top_number == 2
  end

  def triple?
    (top_number % 3).zero?
  end

  def quadruple?
    top_number == 4
  end

  def beats_per_bar
    compound? ? top_number / 3 : top_number
  end

  def counts_per_bar
    top_number
  end

  # As a fraction of a whole note.
  def bar_length
    Rational(top_number, bottom_number)
  end

  def counts_per_quarter_note
    0.25 / count_unit.relative_value
  end

  def beat_strength(count, tick: 0)
    return strong_ticks.include?(tick) ? 40 : 20 unless tick.to_i.zero?
    return 100 if count == 1

    strong_count?(count) ? 80 : 60
  end

  def ticks_per_count
    @ticks_per_count ||= count_unit.ticks
  end

  # The rhythmic unit for the count (bottom number).
  # This unit is also used as "beats" in a sequencer context
  #   For example, "1:3:000"
  def count_unit
    HeadMusic::Rudiment::RhythmicUnit.for_denominator_value(bottom_number)
  end

  def beat_value
    @beat_value ||= compound? ? dotted_denominator_value(bottom_number / 2) : count_unit_value
  end

  # for consistency with conversational usage
  alias_method :beat_unit, :beat_value

  # The span of one default beam group for this meter, as a RhythmicValue.
  # This is a distinct concern from #beat_value: it is the boundary unit used
  # to decide where beams break.
  def beam_group_unit
    @beam_group_unit ||=
      if compound?
        beat_value
      elsif bottom_number >= 8
        whole_bar_beam_group_unit
      else
        count_unit_value
      end
  end

  def to_s
    [top_number, bottom_number].join("/")
  end

  def ==(other)
    to_s == other.to_s
  end

  def strong_counts
    @strong_counts ||= (1..counts_per_bar).select { |count| count == 1 || strong_count?(count) }
  end

  # From the downbeat; a count past the bar runs on in this meter.
  def subticks_at(count, tick = 0, subtick = 0)
    ((count - 1) * ticks_per_count + tick) * HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_TICK + subtick
  end

  def strong_ticks
    @strong_ticks ||= [2, 3, 4].map { |sixths| ticks_per_count * (sixths / 6.0) }
  end

  private

  def ensure_symbol_matches!
    return if symbol.nil?

    signature = NAMED[self.class.symbol_name(symbol)]
    raise ArgumentError, "the #{symbol.inspect} symbol is #{signature}, not #{self}" unless signature == to_s
  end

  # For simple meters with an eighth-or-shorter denominator (e.g. 2/8, 3/8),
  # the whole bar is a single beam group. A triple grouping (3/8) is a dotted
  # value of the half-denominator unit; a duple grouping (2/8) spans the bar.
  # Asymmetric meters (5/8, 7/16, ...) are out of scope: their bar has no
  # single power-of-two unit, so the group unit falls back to the count unit
  # (each count its own group) rather than raising on a nil unit.
  def whole_bar_beam_group_unit
    return dotted_denominator_value(bottom_number / 2) if triple?

    unit = HeadMusic::Rudiment::RhythmicUnit.for_denominator_value(bottom_number / top_number)
    HeadMusic::Rudiment::RhythmicValue.new(unit || count_unit)
  end

  def count_unit_value
    HeadMusic::Rudiment::RhythmicValue.new(count_unit)
  end

  # A dotted value of the rhythmic unit for the given denominator (e.g. the
  # dotted-quarter beat of a 6/8 meter for denominator 4).
  def dotted_denominator_value(denominator)
    unit = HeadMusic::Rudiment::RhythmicUnit.for_denominator_value(denominator)
    unit && HeadMusic::Rudiment::RhythmicValue.new(unit, dots: 1)
  end

  # The middle count of an even bar, or the first of each group of three in a
  # compound one.
  def strong_count?(count)
    (counts_per_bar.even? && count - 1 == counts_per_bar / 2) || (compound? && count % 3 == 1)
  end
end
