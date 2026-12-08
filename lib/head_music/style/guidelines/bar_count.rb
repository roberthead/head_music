# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Holds a passage to a number of bars, counted from the first entry of any
# voice to the end of the last note of any, so a staggered entry is no missing
# bar. Configure with an Integer for an exact count or any Range, e.g.
# BarCount.with(8), BarCount.with(8..12), BarCount.with(8..),
# BarCount.with(..12).
#
# The length is a fault of the flow, marked once on the notes of every voice. A
# short passage marks every note, with fitness actual / minimum, as
# MinimumNotes does. A long one marks the notes sounding past the limit, with
# fitness scaled by their share of the flow's notes, as MaximumNotes does.
class HeadMusic::Style::Guidelines::BarCount < HeadMusic::Style::Guideline
  scope :flow

  def self.with(bars, **options)
    super(bars: range_for(bars), **options)
  end

  def self.range_for(bars)
    range = bars.is_a?(Integer) ? (bars..bars) : bars
    raise ArgumentError, "BarCount takes an Integer or a Range of bars, not #{bars.inspect}" unless range.is_a?(Range)

    range
  end

  def self.limits(config)
    range = config.fetch(:bars)
    maximum = range.end && (range.exclude_end? ? range.end - 1 : range.end)
    [range.begin, maximum]
  end

  def self.form(config)
    minimum, maximum = limits(config)
    if minimum == maximum then :exact
    elsif maximum.nil? then :at_least
    elsif minimum.nil? then :at_most
    else :between
    end
  end

  def self.violation_key(config = {})
    violation_key_for(form(config))
  end

  def self.render_instruction(config)
    render_template("guidelines.#{template_key}.instruction.#{form(config)}", config)
  end

  def self.template_values(config)
    minimum, maximum = limits(config)
    case form(config)
    when :exact, :at_least then count_values(minimum)
    when :at_most then count_values(maximum)
    else between_values(minimum, maximum)
    end
  end

  # The words serve a sentence that spells its numerals; the integers serve one
  # that cannot, where the word would need the gender of the noun for "bar".
  def self.between_values(minimum, maximum)
    {
      minimum: HeadMusic::Style::Template.number_word(minimum),
      maximum: HeadMusic::Style::Template.number_word(maximum),
      minimum_bars: minimum,
      maximum_bars: maximum
    }
  end

  def marks
    return [] if flow_notes.empty?
    return short_mark if minimum && bar_count < minimum

    long_mark if maximum && bar_count > maximum
  end

  private

  def minimum
    self.class.limits(options).first
  end

  def maximum
    self.class.limits(options).last
  end

  def short_mark
    HeadMusic::Style::Mark.for_all(flow_notes, fitness: bar_count.to_f / minimum)
  end

  def long_mark
    share = notes_past_limit.length.to_f / flow_notes.length
    HeadMusic::Style::Mark.for_all(notes_past_limit, fitness: HeadMusic::PENALTY_FACTOR**share)
  end

  def notes_past_limit
    last_allowed_bar = first_bar + maximum - 1
    flow_notes.select { |note| last_bar_of(note) > last_allowed_bar }
  end

  def flow_notes
    @flow_notes ||= voices.flat_map(&:notes)
  end

  def bar_count
    flow_notes.map { |note| last_bar_of(note) }.max - first_bar + 1
  end

  def first_bar
    flow_notes.map { |note| note.position.bar_number }.min
  end

  # A note tied across the barline sounds in the bar it reaches.
  def last_bar_of(note)
    note.next_position.ending_bar_number
  end
end
