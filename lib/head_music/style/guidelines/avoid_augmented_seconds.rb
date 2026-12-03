# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Marks a melodic augmented second that lies outside a diminished seventh
# outline.
#
# "The awkward and unvocal interval of an augmented 2nd that occurs between
# the unaltered sixth scale step and the raised seventh step (A-flat to
# B-natural in C minor) is generally avoided in melodic lines. The exceptions
# are chiefly in passages that outline a diminished seventh chord" (Kennan,
# Counterpoint, 3rd ed., p. 12).
class HeadMusic::Style::Guidelines::AvoidAugmentedSeconds < HeadMusic::Style::Guideline
  # Example 18 breaks the chord D-F-G sharp-B around each augmented second, so
  # an outline is read as four consecutive notes that hold at least three
  # tones of one diminished seventh chord and nothing else.
  OUTLINE_LENGTH = 4
  FEWEST_CHORD_TONES = 3
  SEMITONES_BETWEEN_CHORD_TONES = 3

  def marks
    phrases.flat_map { |phrase| augmented_seconds(phrase) - outlined_pairs(phrase) }
      .map { |pair| HeadMusic::Style::Mark.for_all(pair) }
  end

  private

  def phrases
    places = HeadMusic::Style::Guideline::Phrases.new(notes)
    notes.chunk_while { |earlier, later| places.following(earlier).equal?(later) }
  end

  def augmented_seconds(phrase)
    phrase.each_cons(2).select { |pair| augmented_second?(*pair) }
  end

  def augmented_second?(earlier, later)
    interval = HeadMusic::Analysis::DiatonicInterval.new(earlier.pitch, later.pitch)
    interval.number == 2 && interval.augmented?
  end

  def outlined_pairs(phrase)
    outlines(phrase).flat_map { |outline| outline.each_cons(2).to_a }
  end

  # A phrase shorter than the outline is read whole.
  def outlines(phrase)
    phrase.each_cons([OUTLINE_LENGTH, phrase.length].min).select { |window| diminished_seventh_outline?(window) }
  end

  def diminished_seventh_outline?(window)
    pitch_classes = window.map { |note| note.pitch.to_i % 12 }.uniq
    pitch_classes.length >= FEWEST_CHORD_TONES &&
      pitch_classes.map { |pitch_class| pitch_class % SEMITONES_BETWEEN_CHORD_TONES }.uniq.one?
  end
end
