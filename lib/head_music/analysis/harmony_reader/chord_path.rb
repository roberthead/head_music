class HeadMusic::Analysis::HarmonyReader
  # The best path through the beats, read both ways: Viterbi over beats and
  # chords, as KeyFinder::KeyPath is over bars and keys. Moving to another
  # root costs more off the strong beats than on them, chords on one root are
  # free, and a silent beat carries the totals through. Linear in the beats.
  class ChordPath
    # +scores+ holds, for each beat, a score for each of ChordVocabulary.chords
    # or nil when the beat is silent; +strengths+ each beat's Beat#strength.
    def initialize(scores, strengths)
      @scores = scores
      @strengths = strengths
    end

    # For each beat, the total of the best path through each chord there,
    # forward and backward together; nil for a silent beat.
    def totals
      raise NotImplementedError
    end
  end
end
