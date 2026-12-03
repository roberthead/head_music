# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Marks two consecutive leaps in one direction whose three notes belong to no
# chord of the style, unless the third note then moves by step.
class HeadMusic::Style::Guidelines::OutlineChordsWithLeaps < HeadMusic::Style::Guideline
  # "When two or more leaps are made in the same direction, the ear interprets
  # all the notes as belonging to the same harmony, assuming that none of them
  # is clearly nonharmonic. Therefore, consecutive leaps should involve only
  # notes that form a harmony acceptable in the style being used" (Kennan,
  # Counterpoint, 3rd ed., p. 13). "If, however, the last note in each case is
  # heard as being nonharmonic and is then resolved, most such successions
  # become usable. Reversing the direction of the second interval ... would
  # make them all acceptable" (p. 14). In a longer run of leaps each pair is
  # judged on its own.
  def marks
    notes.filter_map do |note|
      outline = outline_from(note)
      HeadMusic::Style::Mark.for_all(outline) if faulty?(outline)
    end
  end

  private

  def faulty?(outline)
    outline.length == 3 && leaps_one_way?(outline) && !chord?(outline) && !resolved?(outline.last)
  end

  def leaps_one_way?(outline)
    intervals = outline.each_cons(2).map { |pair| interval_between(*pair) }
    intervals.all?(&:leap?) && intervals.map(&:direction).uniq.one?
  end

  def chord?(outline)
    HeadMusic::Style::Guideline::ChordOutline.new(outline.map(&:pitch)).chord?
  end

  def resolved?(note)
    following = phrases.following(note)
    !following.nil? && interval_between(note, following).step?
  end

  def outline_from(note)
    second = phrases.following(note)
    third = second && phrases.following(second)
    [note, second, third].compact
  end

  def interval_between(first, second)
    HeadMusic::Analysis::MelodicInterval.new(first, second)
  end

  def phrases
    @phrases ||= HeadMusic::Style::Guideline::Phrases.new(notes)
  end
end
