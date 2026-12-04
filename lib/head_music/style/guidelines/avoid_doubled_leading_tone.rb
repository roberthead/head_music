# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Both voices on the leading tone of the key in force while a strong beat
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
#
# The key in force is the key region KeyFinder reads in the bar where the note
# begins, so a passage that has modulated is judged by its own leading tone.
# The finder is told the piece begins and ends in its notated key, without
# which a two-bar exercise that ends on its dominant reads in the dominant. A
# mode, or a signature that names no key, counts as the major or minor key on
# its tonic, by its third.
class HeadMusic::Style::Guidelines::AvoidDoubledLeadingTone < HeadMusic::Style::Guideline
  # Measured on Bach's fifteen inventions and this guideline's own examples,
  # which agree from 0.4 to 0.8. At 0.3 a two-bar example changes key within
  # itself, and at 1.0 the three bars of F♯ minor in Invention No. 12 stay in
  # A major.
  REGION_CHANGE_PENALTY = 0.5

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
    line.notes.select { |note| note.pitch.spelling == leading_tone_in(note.position.bar_number) }
  end

  def leading_tone_in(bar_number)
    @leading_tones ||= {}
    @leading_tones[bar_number] ||= begin
      tonic = key_in(bar_number).tonic_spelling
      HeadMusic::Rudiment::Spelling.from_number_and_letter(tonic.pitch_class.to_i - 1, tonic.letter_name.steps_down(1))
    end
  end

  def key_in(bar_number)
    key_regions.reverse_each.find { |region| region.bar_number <= bar_number }.key
  end

  def key_regions
    @key_regions ||= HeadMusic::Analysis::KeyFinder.new(
      flow, home: home_key, change_penalty: REGION_CHANGE_PENALTY, window: 0
    ).regions
  end

  def home_key
    third = key_signature.scale_type.ascending_intervals.first(2).sum
    HeadMusic::Rudiment::Key.get("#{tonic_spelling} #{(third == 3) ? :minor : :major}")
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
