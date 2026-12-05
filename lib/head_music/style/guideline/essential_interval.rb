module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # Whether two notes sounding together are an essential interval, "one in
  # which both notes belong to the harmony implied" (Kennan, p. 30), as a
  # HarmonyReader reads the harmony. Both are chord tones of a beat it names,
  # and:
  #
  # - a fourth has had its root in the lower voice since the reader began to
  #   read that root, "the implied harmony ... felt to be in root position
  #   from the time the root is first heard in the bass" (p. 32);
  # - a second or seventh has another member of its chord in its beat or in
  #   the beat before or after, "providing that the other members of the
  #   implied seventh chord precede or follow closely" (p. 44).
  #
  # On a beat the reader does not name, no chord is guessed at: the interval
  # is essential when each note is reached and left by leap.
  class EssentialInterval
    FOURTH = 5

    def initialize(reader)
      @reader = reader
      @phrases = {}
    end

    def essential?(notes, position)
      harmony = @reader.at(position)
      return notes.all? { |note| leapt_to_and_from?(note) } unless harmony&.named?
      return false unless notes.all? { |note| harmony.chord_tone?(note) }

      lower, upper = notes.sort_by { |note| note.pitch.to_i }
      if (upper.pitch.to_i - lower.pitch.to_i) % 12 == FOURTH
        root_heard?(harmony, lower.voice, position)
      else
        other_member?(harmony, notes)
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

    def other_member?(harmony, notes)
      members = harmony.chord.pitch_class_numbers - notes.map { |note| number(note) }
      @reader.around(harmony).flat_map(&:notes).any? { |note| members.include?(number(note)) }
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
