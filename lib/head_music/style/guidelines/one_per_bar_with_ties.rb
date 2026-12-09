# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# First species where a note may be tied: every bar, from the first to the
# last any voice sounds in, is filled by one note struck on its downbeat or
# held into it from the bar before. "In first species the occasional use of ties is
# possible" (Salzer and Schachter, p. 19), and a tied whole note is one note
# that sounds in both bars, which OnePerBar would mark in each.
class HeadMusic::Style::Guidelines::OnePerBarWithTies < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::BarSpan

  def marks
    return [] if notes.empty?

    (1..final_bar_number).reject { |bar_number| filled?(bar_number) }
      .map { |bar_number| mark_bar(bar_number) }
  end

  private

  def final_bar_number
    voices.filter_map { |part| part.notes.last }.map { |note| final_bar_number_of(note) }.max
  end

  def filled?(bar_number)
    note = voice.note_at(downbeat_of(bar_number))
    !note.nil? && note.next_position >= downbeat_of(bar_number + 1)
  end
end
