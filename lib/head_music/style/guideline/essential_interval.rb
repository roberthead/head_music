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
      index = @reader.beats.at(position)&.index
      harmony = index && harmonies[index]
      return notes.all? { |note| leapt_to_and_from?(note) } unless harmony&.named?
      return false unless notes.all? { |note| harmony.chord_tone?(note) }

      lower, upper = notes.sort_by { |note| note.pitch.to_i }
      if (upper.pitch.to_i - lower.pitch.to_i) % 12 == FOURTH
        root_heard?(index, lower, position)
      else
        other_member?(index, notes)
      end
    end

    private

    delegate :harmonies, to: :@reader

    def root_heard?(index, lower, position)
      since_root(index).flat_map(&:notes).any? do |note|
        note.voice.equal?(lower.voice) && note.position <= position && number(note) == root(harmonies[index])
      end
    end

    # The beats read on this beat's root without a break, up to it.
    def since_root(index)
      first = index
      first -= 1 while first.positive? && harmonies[first - 1].chord && root(harmonies[first - 1]) == root(harmonies[index])
      harmonies[first..index]
    end

    def other_member?(index, notes)
      members = harmonies[index].chord.pitch_class_numbers - notes.map { |note| number(note) }
      harmonies[[index - 1, 0].max..index + 1].flat_map(&:notes).any? { |note| members.include?(number(note)) }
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

    def root(harmony) = harmony.chord.pitch_class_numbers.first

    def number(note) = note.pitch.pitch_class.to_i
  end
end
