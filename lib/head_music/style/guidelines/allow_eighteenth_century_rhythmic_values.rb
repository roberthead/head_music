# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Note values for eighteenth-century free counterpoint: the whole note through
# the thirty-second, with at most one dot, tied freely. In Bach "the use in
# both voices of the same values (sixteenth notes, eighth notes, and an
# occasional quarter note) gives the two a high degree of rhythmic unity"
# (Kennan, p. 21).
#
# A dotted or tied note followed directly by a shorter one begins on a
# position at least as strong as that note's, "so that the length of the note
# and the strength of the beat will be mutually supportive" (pp. 16-17).
class HeadMusic::Style::Guidelines::AllowEighteenthCenturyRhythmicValues < HeadMusic::Style::Guideline
  PERMITTED_UNIT_NAMES = %w[whole half quarter eighth sixteenth thirty-second].freeze

  def marks
    HeadMusic::Style::Mark.for_each(notes.reject { |note| permitted_values?(note) && placed?(note) })
  end

  private

  def permitted_values?(note)
    note.rhythmic_duration.values.all? { |value| PERMITTED_UNIT_NAMES.include?(value.unit_name) && value.dots <= 1 }
  end

  def placed?(note)
    shorter = shorter_note_after(note)
    shorter.nil? || note.position.strength >= shorter.position.strength
  end

  # The note that begins where a dotted or tied note ends, when it is shorter.
  def shorter_note_after(note)
    return unless dotted_or_tied?(note)

    later = following_note(note)
    later if later && later.position == note.next_position && later.rhythmic_duration < note.rhythmic_duration
  end

  def dotted_or_tied?(note)
    values = note.rhythmic_duration.values
    values.length > 1 || values.first.dots.positive?
  end
end
