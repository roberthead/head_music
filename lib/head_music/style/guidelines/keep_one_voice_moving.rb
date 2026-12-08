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
  scope :flow

  SLACKENING = 2

  def marks
    return [] unless voices.count { |part| part.notes.any? } > 1

    halts.map do |earlier, later|
      HeadMusic::Style::Mark.new(earlier, later, voice_events: notes_sounding_between(earlier, later))
    end
  end

  private

  def halts
    spans.each_index.select { |index| halt?(index) }.map { |index| spans[index] }
  end

  # A longer note that the motion slows to, or quickens from, is no halt: the
  # span is measured against the motion on each side of it, and there must
  # have been motion before it.
  def halt?(index)
    return false if final_approach?(index) || before(index).empty?

    [before(index), after(index)].reject(&:empty?).all? { |lengths| span_lengths[index] > SLACKENING * unit(lengths) }
  end

  def final_approach?(index)
    attacks.last - attacks[index] < bar_subticks_at(index)
  end

  # The distance that fills most of the time, so that two passing eighths do
  # not set the motion of a bar of quarters. Of two that fill as much, the
  # shorter.
  def unit(lengths)
    lengths.tally.max_by { |length, count| [length * count, -length] }.first
  end

  # The lengths of the spans that end within a bar's length before this one
  # begins.
  def before(index)
    earliest = attacks[index] - bar_subticks_at(index)
    span_lengths[attacks.bsearch_index { |attack| attack > earliest }.pred.clamp(0..)...index]
  end

  # The lengths of the spans that begin within a bar's length after this one
  # ends.
  def after(index)
    latest = attacks[index + 1] + bar_subticks_at(index)
    span_lengths[index + 1...attacks.bsearch_index { |attack| attack >= latest }]
  end

  def spans
    @spans ||= positions.each_cons(2).to_a
  end

  def span_lengths
    @span_lengths ||= attacks.each_cons(2).map { |earlier, later| later - earlier }
  end

  def attacks
    @attacks ||= positions.map { |position| subticks_to(position) }
  end

  def bar_subticks_at(index)
    bar_subticks(positions[index])
  end

  def notes_sounding_between(earlier, later)
    voices.flat_map(&:notes).select { |note| note.position < later && note.next_position > earlier }
  end
end
