# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Flags a flow that does not have the number of sounding voices a guide is
# written for, e.g. VoiceCount.with(3). A gate: rules about a chord of three
# voices have nothing to say about two.
class HeadMusic::Style::Guidelines::VoiceCount < HeadMusic::Style::Guideline
  scope :flow

  def self.with(count, **options)
    super(voices: count, **options)
  end

  def self.template_values(config) = count_values(config.fetch(:voices))

  def marks
    return if sounding_voices.length == options.fetch(:voices)
    return no_voice_events_mark if sounding_voices.empty?

    HeadMusic::Style::Mark.for_all(sounding_voices.flat_map(&:notes), fitness: 0)
  end

  private

  def sounding_voices
    @sounding_voices ||= voices.select { |part| part.notes.any? }
  end
end
