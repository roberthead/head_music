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
  class EssentialInterval
    FOURTH = 5

    def initialize(reader)
      @reader = reader
    end

    def essential?(notes, position)
      index = @reader.beats.at(position)&.index
      harmony = index && harmonies[index]
      return false unless harmony&.named? && notes.all? { |note| harmony.chord_tone?(note) }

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

    def root(harmony) = harmony.chord.pitch_class_numbers.first

    def number(note) = note.pitch.pitch_class.to_i
  end
end
