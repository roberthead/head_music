# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline
class HeadMusic::Style::Guidelines::OneToOne < HeadMusic::Style::Guideline
  scope :texture

  def marks
    return unless companion_sounds?

    HeadMusic::Style::Mark.for_each(
      notes_without_match(voice, companion) + notes_without_match(companion, voice)
    )
  end

  private

  def notes_without_match(voice1, voice2)
    voice1.notes.reject do |voice1_note|
      voice2.notes.map(&:position).include?(voice1_note.position)
    end
  end
end
