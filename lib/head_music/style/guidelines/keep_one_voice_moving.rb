# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Marks a span in which no voice attacks a note for more than twice the
# passage's unit of motion, whether the voices hold or rest. The unit is the
# commonest distance between one attack and the next, in any voice.
# "Ordinarily a cessation of motion in both voices at the same time gives a
# static and undesirable effect ... but an occasional brief slackening of the
# motion is quite acceptable", as an eighth and two sixteenths "rather than"
# four sixteenths (Kennan, p. 76): one unit missed is a slackening, two a
# halt. At a cadence inside the piece "at least one of the voices keeps the
# rhythm going" (p. 28).
#
# The last attack of the piece is the final arrival, and nothing is
# measured after it: the motion may be "carried through to the last strong
# beat" or "simply stopped in both voices at the beginning of the last
# measure" (p. 76).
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
    spans.select { |span| ticks_in(span) > SLACKENING * unit }
  end

  def spans
    @spans ||= positions.each_cons(2).to_a
  end

  # Of two distances equally common, the shorter is the motion.
  def unit
    @unit ||= spans.map { |span| ticks_in(span) }.tally.max_by { |ticks, count| [count, -ticks] }.first
  end

  def ticks_in(span)
    span.map { |position| ticks_to(position) }.reverse.reduce(:-)
  end

  def ticks_to(position)
    meter = position.meter
    ((position.bar_number - 1) * meter.counts_per_bar + position.count - 1) * meter.ticks_per_count + position.tick
  end

  def notes_sounding_between(earlier, later)
    notes.select { |note| note.position < later && note.next_position > earlier }
  end
end
