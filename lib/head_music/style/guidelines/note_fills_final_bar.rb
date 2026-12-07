# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Checks that the final bar contains a single note that fills the entire measure.
class HeadMusic::Style::Guidelines::NoteFillsFinalBar < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::BarSpan

  def marks
    return unless notes.any?

    bar_notes = notes_in_bar(last_bar_number)
    return if bar_notes.one? && last_note.rhythmic_duration.fraction == flow.bar_length(last_bar_number)

    HeadMusic::Style::Mark.for_all(bar_notes)
  end
end
