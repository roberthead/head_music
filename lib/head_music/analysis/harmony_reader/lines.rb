class HeadMusic::Analysis::HarmonyReader
  # Each voice's notes as a line: which voice is the lower, and how a line
  # reaches and leaves a note. A note's neighbors are the notes before and
  # after it in its phrase, beyond any repetitions of its pitch; a rest ends
  # a phrase.
  class Lines
    STEP = (1..2)

    def initialize(beats)
      @beats = beats
      @numbers = Hash.new { |numbers, note| numbers[note] = note.pitch.to_i }.compare_by_identity
    end

    # A note's pitch as a MIDI note number; a chord's is its top note's.
    def number(note) = @numbers[note]

    def steps_around(note)
      neighbors.fetch(note).count { |other| STEP.cover?((number(other) - number(note)).abs) }
    end

    # The next note of the note's phrase.
    def following(note) = successors[note]

    # Lowest on average; nil unless two voices sound.
    def lower_voice
      return @lower_voice if defined?(@lower_voice)

      @lower_voice = lines.min_by { |_, line| line.sum { |note| number(note) }.fdiv(line.length) }.first if lines.length > 1
    end

    private

    def lines
      @lines ||= @beats.notes.group_by(&:voice).transform_values { |line| line.sort_by { |note| @beats.onset_of(note) } }
    end

    def phrases
      lines.each_value.flat_map { |line| line.slice_when { |note, following| @beats.finish_of(note) < @beats.onset_of(following) }.to_a }
    end

    def successors
      @successors ||= phrases.each_with_object({}.compare_by_identity) do |phrase, successors|
        phrase.each_cons(2) { |note, following| successors[note] = following }
      end
    end

    def neighbors
      @neighbors ||= phrases.each_with_object({}.compare_by_identity) do |phrase, neighbors|
        runs = phrase.chunk_while { |note, following| number(note) == number(following) }
        [nil, *runs, nil].each_cons(3) do |before, run, after|
          around = [before&.last, after&.first].compact
          run.each { |note| neighbors[note] = around }
        end
      end
    end
  end
end
