# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A tone in one chord and its chromatic alteration in the next, in one voice
# or in two. "When using the leading tone at the end of an exercise in minor
# the student should take care to avoid the natural seventh step in the
# preceding measure. A direct chromatic progression in the same voice is, of
# course, excluded." Between two voices it is a cross relation, which "can be
# logical and beautiful. Because, however, it implies chromaticism, it is not
# appropriate to species exercises" (Salzer and Schachter, p. 34).
class HeadMusic::Style::Guidelines::AvoidCrossRelations < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::ChordContext

  scope :flow

  def marks
    progressions.flat_map { |earlier, later| alterations(earlier, later) }
      .map { |pair| HeadMusic::Style::Mark.for_all(pair) }
  end

  private

  def alterations(earlier, later)
    earlier.notes.product(later.notes).select { |first, second| altered?(first.spelling, second.spelling) }
  end

  def altered?(first, second)
    first.letter_name == second.letter_name && first != second
  end
end
