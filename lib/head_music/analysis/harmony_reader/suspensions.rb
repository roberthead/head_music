class HeadMusic::Analysis::HarmonyReader
  # The suspensions of a flow. A note is suspended in a beat when it is held
  # into the beat, another voice strikes a dissonance against it as the beat
  # begins, and it then steps down to a consonance. It resolves inside the
  # beat, or as the beat ends if the note struck against it has held. Such a
  # note stands in the beat for the note it resolves to, which is the
  # chord's.
  #
  # A held note that steps down to another dissonance is no suspension: the
  # note struck against it was the nonharmonic one. A seventh prepared and
  # resolved this way is read as a suspension too, where an analyst may name
  # a seventh chord.
  class Suspensions
    # In half steps between two notes, octaves aside: seconds, sevenths, and
    # the fourth are dissonant; the tritone is neither.
    DISSONANCES = [1, 2, 5, 10, 11].freeze
    CONSONANCES = [0, 3, 4, 7, 8, 9].freeze
    RESOLUTIONS = [-2, -1].freeze

    def initialize(beats, lines)
      @beats = beats
      @lines = lines
    end

    # The note a suspended note resolves to; nil for any other note.
    def resolution(note, beat)
      return unless held_through_onset?(note, beat)

      following = @lines.following(note)
      following if following && resolves?(note, following) && struck_against?(note, beat) && consonant?(following)
    end

    private

    def held_through_onset?(note, beat)
      @beats.onset_of(note) < beat.onset && @beats.finish_of(note) <= beat.finish
    end

    def resolves?(note, following)
      RESOLUTIONS.include?(@lines.number(following) - @lines.number(note))
    end

    def struck_against?(note, beat)
      finish = @beats.finish_of(note)
      others(note, beat).any? do |other|
        @beats.onset_of(other) == beat.onset && DISSONANCES.include?(interval(note, other)) &&
          (finish < beat.finish || @beats.finish_of(other) >= finish)
      end
    end

    def consonant?(resolution)
      onset = @beats.onset_of(resolution)
      others(resolution, @beats.at(resolution.position)).all? do |other|
        !sounding_at?(other, onset) || CONSONANCES.include?(interval(resolution, other))
      end
    end

    def others(note, beat)
      @beats.notes_in(beat).reject { |other| other.voice.equal?(note.voice) }
    end

    def sounding_at?(note, onset)
      @beats.onset_of(note) <= onset && @beats.finish_of(note) > onset
    end

    def interval(note, other)
      (@lines.number(note) - @lines.number(other)).abs % 12
    end
  end
end
