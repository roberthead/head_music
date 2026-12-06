module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # Whether two notes sounding together are an essential interval, "one in
  # which both notes belong to the harmony implied" (Kennan, p. 30), as a
  # HarmonyReader reads the harmony. Both are chord tones of a beat it names,
  # and:
  #
  # - a fourth falls off the strong beat, "on a weak beat in a fast tempo or
  #   with a short time value" (p. 32), and has had its root in the lower
  #   voice since the reader began to read that root: "the implied harmony (for instance, B-flat major in
  #   Example 22a) is felt to be in root position from the time the root is
  #   first heard in the bass" (p. 32);
  # - a second or seventh, which lies between a seventh chord's root and its
  #   seventh, has the chord's third within two beats: "providing that the
  #   other members of the implied seventh chord precede or follow closely"
  #   (p. 44), and "the third of the chord is a highly necessary member"
  #   (p. 22). Two beats is as far as Bach's third stands from the seventh in
  #   bar 8 of Invention No. 1. He names no beat for it, and prints the
  #   seventh of Example 13b (p. 44) on a first beat.
  #
  # On a beat the reader does not name, no chord is guessed at: the interval
  # is essential when it falls off the strong beat and each note is reached
  # and left by leap.
  class EssentialInterval
    FOURTH = 5
    THIRD = 1
    CLOSELY = 2

    def initialize(reader)
      @reader = reader
      @phrases = {}
    end

    def essential?(notes, position)
      harmony = @reader.at(position)
      return !position.strong? && notes.all? { |note| leapt_to_and_from?(note) } unless harmony&.named?
      return false unless notes.all? { |note| harmony.chord_tone?(note) }

      lower, upper = notes.sort_by { |note| note.pitch.to_i }
      if (upper.pitch.to_i - lower.pitch.to_i) % 12 == FOURTH
        !position.strong? && root_heard?(harmony, lower.voice, position)
      else
        third_close?(harmony)
      end
    end

    private

    def root_heard?(harmony, voice, position)
      first = roots_heard.fetch(harmony)[voice]
      !first.nil? && first <= position
    end

    # For each harmony, where each voice first sounded its root in the beats
    # read on that root without a break, up to it.
    def roots_heard
      @roots_heard ||= runs_on_a_root.each_with_object({}.compare_by_identity) do |run, all|
        heard = {}
        run.each do |harmony|
          harmony.notes.each { |note| heard[note.voice] ||= note.position if number(note) == root(harmony) }
          all[harmony] = heard.dup
        end
      end
    end

    def runs_on_a_root
      @reader.harmonies.chunk_while { |earlier, later| root(earlier) && root(earlier) == root(later) }
    end

    def third_close?(harmony)
      third = harmony.chord.pitch_class_numbers[THIRD]
      @reader.around(harmony, CLOSELY).flat_map(&:notes).any? { |note| number(note) == third }
    end

    # A note struck again is reached as its first sounding was and left as its
    # last is. A missing neighbor is not a step.
    def leapt_to_and_from?(note)
      phrases = @phrases[note.voice] ||= HeadMusic::Style::Guideline::Phrases.new(note.voice.notes)
      [:preceding, :following].none? do |side|
        neighbor = phrases.public_send(side, note)
        neighbor = phrases.public_send(side, neighbor) while neighbor && neighbor.pitch == note.pitch
        neighbor && HeadMusic::Analysis::MelodicInterval.new(note, neighbor).step?
      end
    end

    def root(harmony) = harmony.chord&.pitch_class_numbers&.first

    def number(note) = note.pitch.pitch_class.to_i
  end
end
