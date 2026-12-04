# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Marks a span in which no voice attacks a note for more than twice the
# passage's unit of motion, whether the voices hold or rest. The unit is the
# commonest distance between one attack and the next, in any voice, read
# twice: in the bar's length before the span and in the bar's length after.
# A span is a halt against both, so a passage may move more slowly than the
# one beside it.
# "Ordinarily a cessation of motion in both voices at the same time gives a
# static and undesirable effect ... but an occasional brief slackening of the
# motion is quite acceptable", as an eighth and two sixteenths "rather than"
# four sixteenths (Kennan, p. 76): one unit missed is a slackening, two a
# halt. At a cadence inside the piece "at least one of the voices keeps the
# rhythm going" (p. 28).
#
# The last attack of the piece is the final arrival. Nothing is measured
# after it, since the motion may be "carried through to the last strong beat"
# or "simply stopped in both voices at the beginning of the last measure"
# (p. 76), nor in the bar's length before it: among Kennan's final cadences
# is the dotted eighth over a quarter that closes Bach's Invention No. 3
# (p. 28, Example 16c).
class HeadMusic::Style::Guidelines::KeepOneVoiceMoving < HeadMusic::Style::Guideline
  strength :weak, because: "an occasional brief slackening of the motion is quite acceptable; only a halt in both voices at once is worth a word"

  SLACKENING = 2

  def marks
    return [] unless cantus_firmus

    halts.map do |earlier, later|
      HeadMusic::Style::Mark.new(earlier, later, voice_events: notes_sounding_between(earlier, later))
    end
  end

  private

  def halts
    spans.each_index.select { |index| halt?(index) }.map { |index| spans[index] }
  end

  # A longer note that the motion slows to, or quickens from, is no halt: the
  # span is measured against the motion on each side of it.
  def halt?(index)
    return false if final_approach?(spans[index])

    running = unit(before(index))
    !!running && [running, unit(after(index))].compact.all? { |unit| lengths[index] > SLACKENING * unit }
  end

  def final_approach?(span)
    ticks_in([span.first, positions.last]) < bar_ticks(span.first.bar_number)
  end

  # The distance that fills most of the time, so that two passing eighths do
  # not set the motion of a bar of quarters. Of two that fill as much, the
  # shorter.
  def unit(indices)
    indices.map { |index| lengths[index] }.tally.max_by { |ticks, count| [ticks * count, -ticks] }&.first
  end

  # The spans that end within a bar's length before this one begins.
  def before(index)
    earliest = starts[index] - bar_ticks(spans[index].first.bar_number)
    (0...index).reverse_each.take_while { |other| starts[other] + lengths[other] > earliest }
  end

  # The spans that begin within a bar's length after this one ends.
  def after(index)
    latest = starts[index] + lengths[index] + bar_ticks(spans[index].last.bar_number)
    (index + 1...spans.length).take_while { |other| starts[other] < latest }
  end

  def spans
    @spans ||= positions.each_cons(2).to_a
  end

  def starts
    @starts ||= spans.map { |span| ticks_to(span.first) }
  end

  def lengths
    @lengths ||= spans.map { |span| ticks_in(span) }
  end

  def ticks_in(span)
    span.map { |position| ticks_to(position) }.reverse.reduce(:-)
  end

  def ticks_to(position)
    ticks_before_bar(position.bar_number) + (position.count - 1) * position.meter.ticks_per_count + position.tick
  end

  # Bars are counted one at a time, since the meter may change between them.
  def ticks_before_bar(bar_number)
    @ticks_before_bar ||= Hash.new do |ticks, number|
      ticks[number] = (number > first_bar_number) ? ticks[number - 1] + bar_ticks(number - 1) : 0
    end
    @ticks_before_bar[bar_number]
  end

  def first_bar_number
    positions.first.bar_number
  end

  def bar_ticks(bar_number)
    meter = flow.meter_at(bar_number)
    meter.counts_per_bar * meter.ticks_per_count
  end

  def notes_sounding_between(earlier, later)
    notes.select { |note| note.position < later && note.next_position > earlier }
  end
end
