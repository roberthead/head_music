module HeadMusic::MIDI
  # The lyric texts a part sings on a pass of the performance. Pass n sings
  # verse n where the flow has one, and verse 1 otherwise. When several
  # voices of a part sing at one onset, the first voice's text wins.
  class LyricEvents
    attr_reader :flow

    def initialize(flow)
      @flow = flow
    end

    # [offset, text] for each onset in the bar where the part sings, offsets
    # exact whole notes into the bar.
    def texts_in(part, bar_number, pass)
      verse = verse_for(pass)
      singers_in(part).fetch(bar_number, {}).filter_map do |offset, singers|
        syllable = singers.lazy.filter_map { |singer| singer.syllable(verse) }.first
        [offset, syllable.hyphen_after? ? "#{syllable.text}-" : syllable.text] if syllable
      end
    end

    private

    def verse_for(pass)
      verses.include?(pass) ? pass : 1
    end

    def verses
      @verses ||= flow.voices.flat_map { |voice| voice.note_events.flat_map { |voice_event| voice_event.syllables.keys } }.uniq
    end

    # {bar number => {offset => sung note events in voice order}}.
    def singers_in(part)
      @singers ||= {}
      @singers[part] ||= part.voices.flat_map(&:note_events).select(&:sung?).each_with_object({}) do |voice_event, by_bar|
        bar_number, offset = HeadMusic::Notation::BarSplitter.exact_start(voice_event)
        ((by_bar[bar_number] ||= {})[offset] ||= []) << voice_event
      end
    end
  end
end
