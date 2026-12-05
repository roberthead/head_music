class HeadMusic::Analysis::HarmonyReader
  # The chord a beat's totals choose, and its rival: the best chord that is
  # another harmony, with the margin the chord leads it by. Chords on one
  # root with one triad are one harmony, so V against V7 is no rivalry, nor
  # is vii° against vii°7. So are chords of one function, which +functions+
  # names for each chord of the vocabulary. A tie goes to the chord earlier
  # in the vocabulary.
  #
  # A beat is too close to call when the margin is small, and not to be
  # named when a note in it is foreign to both the chord and the key.
  class Reading < Data.define(:chord, :rival, :margin, :foreign)
    CHORDS = HeadMusic::Analysis::ChordVocabulary.chords
    HARMONIES = CHORDS.map { |chord| [chord.root_number, chord.pitch_class_numbers.first(3)] }.freeze

    def initialize(chord:, rival:, margin:, foreign: false) = super

    def self.from(totals, functions = [])
      chord = leader(totals, totals.each_index)
      function = functions[chord]
      rival = leader(totals, totals.each_index.reject { |index| HARMONIES[index] == HARMONIES[chord] || (function && functions[index] == function) })
      new(chord: CHORDS[chord], rival: CHORDS[rival], margin: totals[chord] - totals[rival])
    end

    def self.leader(totals, indexes)
      indexes.max_by { |index| [totals[index], -index] }
    end
    private_class_method :leader

    def ambiguous? = foreign || margin < TUNING[:ambiguity_margin]
  end
end
