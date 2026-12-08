# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline for fourth species suspension treatment.
# A suspension has three parts:
# 1. Preparation: The note is consonant with the current cantus firmus note.
# 2. Suspension: The cantus firmus moves; the counterpoint sustains, becoming dissonant.
# 3. Resolution: The counterpoint resolves by step down to a consonance.
class HeadMusic::Style::Guidelines::SuspensionTreatment < HeadMusic::Style::Guideline
  def marks
    return [] unless companion_sounds?

    HeadMusic::Style::Mark.for_each(improperly_treated_suspensions)
  end

  private

  def improperly_treated_suspensions
    dissonant_suspensions.reject { |note, cf_note| properly_treated?(note, cf_note) }.map(&:first)
  end

  def dissonant_suspensions
    companion.notes[1..].filter_map do |cf_note|
      cp_note = suspended_cp_note(cf_note)
      [cp_note, cf_note] if cp_note && dissonant_with_companion_at?(cf_note.position)
    end
  end

  # The counterpoint note sounding under the cantus firmus note, but only when it
  # began earlier (a note held over, i.e. a suspension).
  def suspended_cp_note(cf_note)
    cp_note = voice.note_at(cf_note.position)
    cp_note if cp_note && cp_note.position < cf_note.position
  end

  def properly_treated?(cp_note, cf_note)
    prepared?(cp_note) && resolved?(cp_note, cf_note)
  end

  def prepared?(cp_note)
    consonant_with_companion_at?(cp_note.position)
  end

  def resolved?(cp_note, _cf_note)
    next_cp = voice.note_following(cp_note.position)
    step_down?(cp_note, next_cp) && consonant_with_companion_at?(next_cp.position)
  end
end
