# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline
class HeadMusic::Style::Guidelines::EndOnTonic < HeadMusic::Style::Guideline
  def marks
    HeadMusic::Style::Mark.for(last_note) if notes.any? && !tonic?(last_note)
  end
end
