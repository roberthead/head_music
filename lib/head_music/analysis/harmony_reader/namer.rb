class HeadMusic::Analysis::HarmonyReader
  # Names a chord of the vocabulary in a key. A chord of the key takes its
  # degree; any other is applied to the degree it is the dominant or leading
  # tone chord of. The inversion is the chord member in the bass, root
  # position without one.
  class Namer
    attr_reader :key

    def initialize(key)
      @key = key
    end

    # A RomanNumeral, or nil for a chord the key does not allow.
    def name(chord, bass_number: nil)
      candidate = HeadMusic::Analysis::HarmonyReader::Candidates.for(key)[chord]
      return unless candidate

      HeadMusic::Analysis::RomanNumeral.new(
        degree: candidate.degree, quality: chord.quality, key: key,
        inversion: chord.pitch_class_numbers.index(bass_number) || 0, applied_to: candidate.applied_to
      )
    end
  end
end
