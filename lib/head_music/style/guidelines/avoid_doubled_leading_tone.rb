# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Both voices on the leading tone of the piece's key while a strong beat
# sounds, in any octaves, whether struck there or held into it. "A doubling of
# it is particularly to be avoided, for if the tendencies of both active tones
# are fulfilled directly, parallel octaves will result. However, if both
# voices move stepwise and in contrary motion through doublings of this sort,
# the result is usually acceptable, especially if the doubled note is not on a
# strong beat" (Kennan, p. 23).
#
# The leading tone is the spelling a half step below the tonic, so the raised
# seventh degree in minor. Moving through is Example 10's: each voice reaches
# the note by step and steps on the same way, one rising as the other falls.
# A rest ends a line, so a note beside one is not passed through.
class HeadMusic::Style::Guidelines::AvoidDoubledLeadingTone < HeadMusic::Style::Guideline
  def marks
    return [] unless cantus_firmus

    HeadMusic::Style::Mark.for_each(doubled_notes)
  end

  private

  def doubled_notes
    leading_tones(voice).select do |note|
      leading_tones(cantus_firmus).any? { |other| faulty_doubling?(note, other) }
    end
  end

  def faulty_doubling?(note, other)
    on_strong_beat?(note, other) && !passed_through_contrarily?(note, other)
  end

  def leading_tones(line)
    line.notes.select { |note| note.pitch.spelling == leading_tone }
  end

  def leading_tone
    @leading_tone ||= HeadMusic::Rudiment::Spelling.from_number_and_letter(
      tonic_spelling.pitch_class.to_i - 1, tonic_spelling.letter_name.steps_down(1)
    )
  end

  def on_strong_beat?(note, other)
    start = [note.position, other.position].max
    finish = [note.next_position, other.next_position].min
    counts_between(start, finish).any?(&:strong?)
  end

  def counts_between(start, finish)
    (start.bar_number..finish.bar_number).flat_map do |bar|
      (1..flow.meter_at(bar).counts_per_bar).map { |count| HeadMusic::Content::Position.new(flow, bar, count, 0) }
    end.select { |position| start <= position && position < finish }
  end

  def passed_through_contrarily?(note, other)
    directions = [note, other].map { |tone| direction_through(tone) }
    directions.none?(&:nil?) && directions.uniq.length == 2
  end

  def direction_through(note)
    phrases = phrases_for(note.voice)
    steps = [[phrases.preceding(note), note], [note, phrases.following(note)]].map do |pair|
      HeadMusic::Analysis::MelodicInterval.new(*pair) if pair.all?
    end
    return unless steps.all? { |interval| interval&.step? }

    steps.map(&:direction).uniq.then { |ways| ways.first if ways.length == 1 }
  end

  def phrases_for(line)
    @phrases ||= {}
    @phrases[line] ||= HeadMusic::Style::Guideline::Phrases.new(line.notes)
  end
end
