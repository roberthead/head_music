class HeadMusic::Analysis::HarmonyReader
  # Names a chord of the vocabulary in a key. A chord of the key takes its
  # degree; any other is applied to the degree whose root the next different
  # chord has, or else to the first degree it could be applied to. The
  # inversion is the chord member in the bass, root position without one.
  class Namer
    attr_reader :key

    def initialize(key)
      @key = key
    end

    # @return [HeadMusic::Analysis::RomanNumeral]
    def name(chord, bass_number: nil, following_root_number: nil)
      raise NotImplementedError
    end
  end
end
