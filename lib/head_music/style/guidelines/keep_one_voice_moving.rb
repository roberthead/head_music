# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Marks a span longer than one beat in which no voice attacks a note,
# whether the voices hold or rest. "Ordinarily a cessation of motion in both
# voices at the same time gives a static and undesirable effect" (Kennan,
# p. 76), and at a cadence inside the piece "at least one of the voices keeps
# the rhythm going" (p. 28).
#
# The last attack of the piece is the final arrival, and nothing is
# measured after it: the motion may be "carried through to the last strong
# beat" or "simply stopped in both voices at the beginning of the last
# measure" (p. 76).
class HeadMusic::Style::Guidelines::KeepOneVoiceMoving < HeadMusic::Style::Guideline
  strength :weak, because: "an occasional brief slackening of the motion is quite acceptable; only a halt in both voices at once is worth a word"

  def marks
    return [] unless cantus_firmus

    halts.map do |earlier, later|
      HeadMusic::Style::Mark.new(earlier, later, voice_events: notes_sounding_between(earlier, later))
    end
  end

  private

  def halts
    positions.each_cons(2).select { |earlier, later| later > earlier + earlier.meter.beat_value }
  end

  def notes_sounding_between(earlier, later)
    notes.select { |note| note.position < later && note.next_position > earlier }
  end
end
