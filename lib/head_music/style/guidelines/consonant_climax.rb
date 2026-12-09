# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline
class HeadMusic::Style::Guidelines::ConsonantClimax < HeadMusic::Style::Guideline
  DISSONANT_VIOLATION_KEY = "guidelines.consonant_climax.violations.dissonant"

  # The notes at one end of a line's range, among the notes of the line.
  Extreme = Struct.new(:notes, :line, :tonic_pitch) do
    def adherent?
      consonant_with_tonic? && (notes.one? || twice_with_a_step_between?)
    end

    def consonant_with_tonic?
      notes.any? && !HeadMusic::Analysis::DiatonicInterval.new(tonic_pitch, notes.first.pitch).dissonant?(:melodic)
    end

    private

    def twice_with_a_step_between?
      notes.length == 2 && notes_between.one? &&
        HeadMusic::Analysis::MelodicInterval.new(notes.first, notes_between.first).step?
    end

    def notes_between
      first, last = notes.map { |note| line.index(note) }
      line[(first + 1)...last]
    end
  end

  def self.violation_keys(config = {})
    super + [DISSONANT_VIOLATION_KEY]
  end

  # Two ways to fail, and a student is owed the one that happened: a climax
  # dissonant with the tonic is a different mistake from a climax that keeps
  # coming back. The guideline already decided which, so it says so.
  def violation_key
    return self.class.violation_key if climax.consonant_with_tonic?

    DISSONANT_VIOLATION_KEY
  end

  def marks
    HeadMusic::Style::Mark.for_each(climax.notes) unless adherent_climax?
  end

  private

  def adherent_climax?
    climax.adherent? || (lower_counterpoint? && low_point.adherent?)
  end

  # The extreme the line is judged by, and the one a failure is marked on.
  def climax
    descending_melody? ? low_point : high_point
  end

  # The lower counterpoint "may employ either a high point or a low point"
  # (Salzer and Schachter, p. 20); a line alone keeps to the high point (p. 5).
  # A voice is the lower one where it sounds the lowest note, so the low point
  # serves where nothing sounds beneath it, whichever voices cross elsewhere.
  def lower_counterpoint?
    low_point.notes.all? { |note| lowest_sounding?(note) }
  end

  def lowest_sounding?(note)
    company = other_voices.flat_map { |part| part.notes_during(note) }
    company.any? && company.all? { |other| other.pitch.midi_note_number > note.pitch.midi_note_number }
  end

  def high_point
    @high_point ||= extreme(climax_notes.map(&:pitch).max)
  end

  def low_point
    @low_point ||= extreme(climax_notes.map(&:pitch).min)
  end

  def extreme(pitch)
    Extreme.new(climax_notes.select { |note| note.pitch == pitch }, notes, tonic_pitch)
  end

  # A tone that steps to a final on the tonic closes the line. It is the
  # cadence and not the climax, however far it reaches.
  def climax_notes
    @climax_notes ||= notes.reject { |note| note.equal?(cadential_neighbor) }
  end

  def cadential_neighbor
    penultimate = notes[-2]
    penultimate if step_between?(penultimate, last_note) && tonic?(last_note)
  end

  def descending_melody?
    # account for the possibility of opening with an octave leap
    high_point.notes.any? && tonic?(high_point.notes.first) &&
      notes.first(2).include?(high_point.notes.first)
  end
end
