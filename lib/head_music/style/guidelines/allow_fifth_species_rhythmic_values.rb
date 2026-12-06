# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Validates that counterpoint notes use only permitted rhythmic values for fifth species.
# Whole notes (final bar only), half notes, quarter notes, and paired stepwise eighth notes
# on weak beats are allowed. No dotted rhythms.
class HeadMusic::Style::Guidelines::AllowFifthSpeciesRhythmicValues < HeadMusic::Style::Guideline
  PERMITTED_UNIT_NAMES = %w[whole half quarter eighth].freeze

  def marks
    [
      *disallowed_unit_marks,
      *dotted_rhythm_marks,
      *whole_note_not_in_final_bar_marks,
      *unpaired_eighth_note_marks,
      *non_stepwise_eighth_note_marks,
      *excess_eighth_note_pair_marks
    ]
  end

  private

  def disallowed_unit_marks
    mark_each(notes.reject { |note| note.rhythmic_duration.values.all? { |value| PERMITTED_UNIT_NAMES.include?(value.unit_name) } })
  end

  def dotted_rhythm_marks
    mark_each(notes.select { |note| dotted?(note) })
  end

  def whole_note_not_in_final_bar_marks
    mark_each(
      notes
        .select { |note| attack_unit_name(note) == "whole" }
        .reject { |note| note.position.bar_number == final_bar_number }
    )
  end

  def unpaired_eighth_note_marks
    mark_each(eighth_notes.reject { |note| paired_eighth?(note) })
  end

  def non_stepwise_eighth_note_marks
    mark_each(
      eighth_notes
        .select { |note| paired_eighth?(note) }
        .reject { |note| stepwise_eighth?(note) }
    )
  end

  def excess_eighth_note_pair_marks
    eighth_notes.group_by { |note| note.position.bar_number }.values.flat_map { |bar_eighths| mark_each(bar_eighths.drop(2)) }
  end

  def mark_each(violating_notes)
    HeadMusic::Style::Mark.for_each(violating_notes)
  end

  def eighth_notes
    @eighth_notes ||= notes.select { |note| eighth?(note) }
  end

  def paired_eighth?(note)
    eighth?(preceding_note(note)) || eighth?(following_note(note))
  end

  def stepwise_eighth?(note)
    step_between?(preceding_note(note), note) || step_between?(note, following_note(note))
  end

  # A tied note is judged by its attack.
  def attack_unit_name(note)
    note.rhythmic_duration.values.first.unit_name
  end

  def eighth?(note)
    !note.nil? && attack_unit_name(note) == "eighth"
  end

  def dotted?(note)
    note.rhythmic_duration.values.any? { |value| value.dots > 0 }
  end

  def final_bar_number
    last_note&.position&.bar_number
  end
end
