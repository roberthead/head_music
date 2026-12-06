module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # A line cut at its rests. The notes between two rests are a phrase, and a
  # note's neighbors are those of its phrase, so nothing read through this
  # reaches across a rest.
  class Phrases
    include Enumerable

    # The phrases of each voice asked for, read once.
    def self.by_voice
      Hash.new { |phrases, voice| phrases[voice] = new(voice.notes) }.compare_by_identity
    end

    def initialize(notes)
      @phrases = notes.slice_when { |earlier, later| earlier.next_position < later.position }.to_a
      @places = {}.compare_by_identity
      @phrases.each do |phrase|
        phrase.each_with_index { |note, index| @places[note] = [phrase, index] }
      end
    end

    def each(&)
      @phrases.each(&)
    end

    def phrase_of(note)
      @places.fetch(note).first
    end

    def preceding(note)
      phrase, index = @places.fetch(note)
      phrase[index - 1] if index.positive?
    end

    def following(note)
      phrase, index = @places.fetch(note)
      phrase[index + 1]
    end
  end
end
