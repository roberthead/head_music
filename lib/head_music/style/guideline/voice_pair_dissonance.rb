module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # Dissonance between the voice and one companion, judged from both sides:
  # the moments the two are dissonant, the notes sounding at each, and one
  # mark for each of the voice's own notes found at fault. The including
  # guideline answers faults_at(position) with the faulty notes of either
  # voice.
  module VoicePairDissonance
    def marks
      return [] unless companion&.notes&.any?

      HeadMusic::Style::Mark.for_each(faulty_notes.select { |note| note.voice == voice }.uniq.sort_by(&:position))
    end

    private

    def companion
      cantus_firmus
    end

    def faulty_notes
      dissonant_positions.flat_map { |position| faults_at(position) }
    end

    def dissonant_positions
      positions.select { |position| dissonant_between?(voice, position) }
    end

    def sounding_notes(position)
      [voice, companion].filter_map { |part| part.note_at(position) }
    end

    def consonant_note?(note)
      !dissonant_between?(note.voice, note.position)
    end

    # Nil-safe: where either voice is silent, nothing is dissonant.
    def dissonant_between?(line, position)
      other = (line == voice) ? companion : voice
      interval = HeadMusic::Analysis::HarmonicInterval.new(other, line, position)
      interval.notes.length == 2 && dissonant_interval?(interval)
    end

    def dissonant_interval?(interval)
      interval.dissonance?(:two_part_harmony)
    end

    # The notes that follow +note+ in +line+, as far as the second strong beat
    # after the position: where a suspension's resolution is looked for.
    def notes_within_two_strong_beats(line, note, position)
      deadline = next_strong_beat(next_strong_beat(position))
      line[(line.index(note) + 1)..].take_while { |later| later.position <= deadline }
    end
  end
end
