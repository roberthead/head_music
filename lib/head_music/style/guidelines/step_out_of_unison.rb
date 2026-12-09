# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# A counterpoint guideline. Salzer and Schachter permit a unison off the
# downbeat "if tied over or followed by stepwise motion" (p. 106), and the
# opening unison is outside the rule (p. 40).
#
# The unison is found with whichever voice shares it, so among three voices
# the answer does not turn on which is the cantus firmus.
class HeadMusic::Style::Guidelines::StepOutOfUnison < HeadMusic::Style::Guideline
  def marks
    leaps_following_unisons.map { |note_pair| HeadMusic::Style::Mark.for_all(note_pair.notes) }
  end

  private

  def leaps_following_unisons
    melodic_note_pairs_following_unisons
      .select(&:leap?)
      .reject { |pair| opening?(pair.first_note) || tied_over?(pair.first_note) }
  end

  def opening?(note)
    note == first_note
  end

  def tied_over?(note)
    note.next_position > note.position.start_of_next_bar
  end

  def melodic_note_pairs_following_unisons
    unison_positions.filter_map do |position|
      following = voice.note_following(position)
      HeadMusic::Content::Voice::MelodicNotePair.new(voice.note_at(position), following) if following
    end
  end

  def unison_positions
    other_voices.flat_map { |part| unisons_with(part) }.map(&:position).uniq(&:to_s)
  end

  def unisons_with(part)
    positions_with(part)
      .map { |position| HeadMusic::Analysis::HarmonicInterval.new(part, voice, position) }
      .select { |interval| interval.notes.length == 2 && interval.perfect_consonance? && interval.unison? }
  end

  def positions_with(part)
    [voice, part].flat_map(&:notes).map(&:position).sort.uniq(&:to_s)
  end
end
