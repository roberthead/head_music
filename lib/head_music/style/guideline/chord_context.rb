module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # What sounds together in every voice at once: the chords of the flow, each
  # with its notes from the lowest up, for a guideline that judges the chord
  # and not a pair of voices. The bass and the top voice are found chord by
  # chord, so a voice that crosses below another is the bass while it is there.
  module ChordContext
    # A chord's fault lies in the notes it marks, and so does a fault of two
    # voices of the chord. A voice asked on its own is shown the marks that
    # touch its notes: every chord it sounds in, and no pair it is not one of.
    def reported_marks
      return super unless viewer

      super.select { |mark| mark.voice_events.any? { |event| event.voice.equal?(viewer) } }
    end

    protected

    # One for each moment any voice attacks a note.
    def simultaneities
      @simultaneities ||= HeadMusic::Analysis::Simultaneity.along(voices)
    end

    # The moments at which every voice that has notes is sounding, where there
    # are two voices or more. A moment with a voice silent is no chord, and
    # the chord rules pass over it.
    def chords
      @chords ||= simultaneities.select { |moment| chord?(moment) }
    end

    def first_chord
      chords.first
    end

    def last_chord
      chords.last
    end

    def middle_chords
      chords[1...-1] || []
    end

    # Each chord with the one that follows it directly.
    def progressions
      @progressions ||= simultaneities.each_cons(2).select { |pair| pair.all? { |moment| chord?(moment) } }
    end

    # Consonant from its bass, or the diminished 6/3, which first species uses
    # "as if it were a consonance" because its tritone lies between the upper
    # voices (Salzer and Schachter, p. 27).
    def consonant_chord?(chord)
      chord.sonority.consonant? || diminished_sixth_chord?(chord)
    end

    def mark_chord(chord)
      HeadMusic::Style::Mark.for_all(chord.notes)
    end

    def mark_chords(marked)
      HeadMusic::Style::Mark.for_all(marked.flat_map(&:notes).uniq)
    end

    private

    def diminished_sixth_chord?(chord)
      chord.intervals_above_bass.all?(&:consonant?) && chord.sonority.pitch_collection.diminished_triad?
    end

    def chord?(moment)
      sounding_voice_count > 1 && moment.notes.length == sounding_voice_count
    end

    def sounding_voice_count
      @sounding_voice_count ||= voices.count { |part| part.notes.any? }
    end
  end
end
