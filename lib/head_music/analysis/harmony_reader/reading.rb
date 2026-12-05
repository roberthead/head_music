class HeadMusic::Analysis::HarmonyReader
  # The chord a beat's totals choose, and its rival: the best chord that is
  # another harmony, with the margin the chord leads it by. Chords on one
  # root with one triad are one harmony, so V against V7 is no rivalry, nor
  # is vii° against vii°7. A tie goes to the chord earlier in the vocabulary.
  class Reading < Data.define(:chord, :rival, :margin)
    CHORDS = HeadMusic::Analysis::ChordVocabulary.chords
    HARMONIES = CHORDS.map { |chord| [chord.root_number, chord.pitch_class_numbers.first(3)] }.freeze

    def self.from(totals)
      chord = leader(totals, totals.each_index)
      rival = leader(totals, totals.each_index.reject { |index| HARMONIES[index] == HARMONIES[chord] })
      new(CHORDS[chord], CHORDS[rival], totals[chord] - totals[rival])
    end

    def self.leader(totals, indexes)
      indexes.max_by { |index| [totals[index], -index] }
    end
    private_class_method :leader

    def ambiguous? = margin < TUNING[:ambiguity_margin]
  end
end
