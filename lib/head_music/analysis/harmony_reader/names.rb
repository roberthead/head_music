class HeadMusic::Analysis::HarmonyReader
  # Makes each beat's ImpliedHarmony of its reading: the chord and its rival
  # as RomanNumerals in the key of the beat's bar, each on its bass, with the
  # margin. Asked beat by beat in order, since a chord's bass may be held
  # from an earlier beat. +keys+ answers a key for a bar number.
  class Names
    def initialize(evidence, keys)
      @beats = evidence.beats
      @basses = Basses.new(evidence)
      @keys = keys
    end

    def harmony(beat, reading)
      HeadMusic::Analysis::ImpliedHarmony.new(position: beat.position, notes: @beats.notes_in(beat), **named(beat, reading))
    end

    private

    # Nothing for a silent beat, which has no reading.
    def named(beat, reading)
      unless reading
        @basses.rest
        return {}
      end

      namer = Namer.new(@keys[beat.bar_number])
      chord, rival = reading.chord, reading.rival
      {
        chord: namer.name(chord, bass_number: @basses.under(beat, chord)),
        rival: namer.name(rival, bass_number: @basses.sounding(beat, rival)),
        margin: reading.margin,
        ambiguous: reading.ambiguous?
      }
    end
  end
end
