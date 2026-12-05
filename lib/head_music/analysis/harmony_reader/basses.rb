class HeadMusic::Analysis::HarmonyReader
  # The chord member each beat's chord stands on, asked beat by beat in
  # order: the lower voice's chord tone in the beat, or else the one the
  # chord last stood on while its root has held. With neither the chord is
  # in root position: the upper voice is no bass.
  class Basses
    def initialize(evidence)
      @evidence = evidence
    end

    # A pitch class number, or nil.
    def under(beat, chord)
      number = sounding(beat, chord) || held(chord)
      @root_number = chord.root_number
      @number = number
    end

    def sounding(beat, chord) = @evidence.bass_number(beat, within: chord)

    private

    def held(chord)
      @number if @root_number == chord.root_number && chord.include?(@number)
    end
  end
end
