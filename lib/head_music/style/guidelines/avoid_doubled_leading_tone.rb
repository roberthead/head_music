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
# Configured with `passing: false` the exception is withdrawn: among three
# voices "the leading tone must not be doubled under any circumstances"
# (Salzer and Schachter, p. 30).
#
# The key in force is the key region HarmonyReader has KeyFinder read in the
# bar where the note begins, so a passage that has modulated is judged by its
# own leading tone. The finder is told the piece begins and ends in its
# notated key, without which a two-bar exercise that ends on its dominant
# reads in the dominant. A mode, or a signature that names no key, counts as
# the major or minor key on its tonic, by its third.
class HeadMusic::Style::Guidelines::AvoidDoubledLeadingTone < HeadMusic::Style::Guideline
  scope :texture

  def self.violation_key(config = {})
    (config[:passing] == false) ? violation_key_for(:without_passing) : super
  end

  # Both, whichever the configuration names, so load-time verification renders
  # each though the registry may hold only one.
  def self.violation_keys(_config = {})
    [violation_key_for(:default), violation_key_for(:without_passing)]
  end

  def self.render_instruction(config)
    return super unless config[:passing] == false

    render_template("guidelines.#{template_key}.instruction_without_passing", config)
  end

  def marks
    return [] unless companion

    doublings.map { |doubling| HeadMusic::Style::Mark.for_all(doubling) }
  end

  private

  # Each doubling is a note of each voice, listed in the flow's order of
  # voices so that either voice finds them alike.
  def doublings
    first, second = flow.voices & [voice, companion]
    leading_tones(first).product(leading_tones(second)).select { |note, other| faulty_doubling?(note, other) }
  end

  def faulty_doubling?(note, other)
    on_strong_beat?(note, other) && !(passing_allowed? && passed_through_contrarily?(note, other))
  end

  def passing_allowed?
    options.fetch(:passing, true)
  end

  def leading_tones(line)
    line.notes.select { |note| note.pitch.spelling == leading_tone_in(note.position.bar_number) }
  end

  def leading_tone_in(bar_number)
    @leading_tones ||= {}
    @leading_tones[bar_number] ||= harmony_reader.key_at(bar_number).leading_tone_spelling
  end

  # Asked for its key regions only, which it reads without reading a chord.
  def harmony_reader
    @harmony_reader ||= HeadMusic::Analysis::HarmonyReader.new(flow)
  end

  def on_strong_beat?(note, other)
    start = [note.position, other.position].max
    finish = [note.next_position, other.next_position].min
    return false unless start < finish

    first = start.strong_beats_in_bar.detect { |beat| beat >= start } || start.start_of_next_bar
    first < finish
  end

  def passed_through_contrarily?(note, other)
    directions = [note, other].map { |tone| direction_through(tone) }
    directions.none?(&:nil?) && directions.uniq.length == 2
  end

  def direction_through(note)
    phrases = phrases_of(note.voice)
    steps = [[phrases.preceding(note), note], [note, phrases.following(note)]].map do |pair|
      HeadMusic::Analysis::MelodicInterval.new(*pair) if pair.all?
    end
    return unless steps.all? { |interval| interval&.step? }

    steps.map(&:direction).uniq.then { |ways| ways.first if ways.length == 1 }
  end
end
