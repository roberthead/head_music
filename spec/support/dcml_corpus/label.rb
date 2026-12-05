module DCMLCorpus
  # One chord of the annotators', read from a row of a harmonies table, in
  # the terms HarmonyReader answers in.
  #
  # The local key is a numeral in the global key. The root and the bass are
  # steps along the line of fifths from the local tonic, whatever the chord
  # is applied to. The degree drops the corpus's `#` and `b`: its `#vii` in
  # minor is the reader's vii°, which the root tells from VII.
  class Label
    QUALITIES = {
      "M" => :major_triad, "m" => :minor_triad, "o" => :diminished_triad,
      "Mm7" => :major_minor_seventh_chord, "mm7" => :minor_minor_seventh_chord,
      "%7" => :half_diminished_seventh_chord, "o7" => :diminished_seventh_chord
    }.freeze
    INVERSIONS = {"" => 0, "6" => 1, "64" => 2, "7" => 0, "65" => 1, "43" => 2, "2" => 3}.freeze
    DOMINANTS = %w[V vii].freeze

    attr_reader :position

    def initialize(row, position)
      @row = row
      @position = position
    end

    def text = @row["chord"]

    def to_s = "#{text} in #{key.name}"

    def key
      @key ||= DCMLCorpus.key_on(@row["localkey"], DCMLCorpus.global_key(@row["globalkey"]))
    end

    def degree = NUMERALS.index(numeral.upcase) + 1

    def applied_to = @row["relativeroot"].to_s.empty? ? nil : @row["relativeroot"]

    # The key of the degree tonicized, through each level of `V/V/V`.
    def tonicized_key
      applied_to && applied_to.split("/").reverse.inject(key) { |within, degree| DCMLCorpus.key_on(degree, within) }
    end

    # Nil outside the reader's vocabulary: a major seventh chord, a minor
    # triad with a major seventh, an augmented triad, and the Neapolitan.
    def quality = neapolitan? ? nil : QUALITIES[@row["chord_type"]]

    def in_vocabulary? = !quality.nil?

    def inversion = INVERSIONS.fetch(@row["figbass"].to_s)

    def root_pitch_class = pitch_class(@row["root"])

    # The chord member the figures put in the bass. `bass_note` is the note
    # written there instead, which under `V6(4)` is the suspension.
    def bass_pitch_class
      return sounding_bass_pitch_class unless in_vocabulary?

      HeadMusic::Analysis::ChordVocabulary.chord(root_pitch_class, quality).pitch_class_numbers[inversion]
    end

    def sounding_bass_pitch_class = pitch_class(@row["bass_note"])

    def pedal = @row["pedal"].to_s

    def pedal? = !pedal.empty?

    def changes = @row["changes"].to_s

    def cadential_six_four? = numeral == "V" && @row["figbass"].to_s.empty? && changes == "64"

    def dominant? = DOMINANTS.include?(numeral)

    # A suspension resolving, `V(4)` to `V`, is one chord; the cadential
    # six-four and the dominant it resolves to are two.
    def same_chord?(other) = identity == other.identity

    protected

    def identity
      [key.name, *@row.values_at("numeral", "figbass", "relativeroot", "chord_type", "pedal"), cadential_six_four?]
    end

    private

    def numeral = @row["numeral"].delete("#b")

    def neapolitan? = @row["numeral"] == "bII"

    def pitch_class(fifths) = (key.tonic_spelling.pitch_class.to_i + 7 * fifths.to_i) % 12
  end
end
