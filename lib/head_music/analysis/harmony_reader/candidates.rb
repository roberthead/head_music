class HeadMusic::Analysis::HarmonyReader
  # The chords of the vocabulary a key allows, and what each scores against a
  # beat's evidence: the key's own chords by rank, and V, V7, vii°, and vii°7
  # of each major or minor degree. Every other chord is masked out.
  class Candidates
    # Every constant the reader is tuned by, with the commit it was measured at.
    TUNING = {}.freeze

    attr_reader :key

    def self.for(key)
      raise NotImplementedError
    end

    def initialize(key)
      @key = key
    end

    # The ChordVocabulary chords the key allows.
    def chords
      raise NotImplementedError
    end

    def include?(chord)
      raise NotImplementedError
    end

    # 0 for a primary chord, 1 secondary, 2 rare, 3 applied; nil outside the key.
    def rank(chord)
      raise NotImplementedError
    end

    def applied?(chord)
      raise NotImplementedError
    end

    # The degrees an applied chord may be applied to, as bare numerals.
    def targets(chord)
      raise NotImplementedError
    end

    # A score for each of ChordVocabulary.chords, in its order, from a beat's
    # twelve weights and its bass.
    def scores(weights, bass_number: nil, bass_weight: 0.0)
      raise NotImplementedError
    end
  end
end
