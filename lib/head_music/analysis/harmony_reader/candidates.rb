class HeadMusic::Analysis::HarmonyReader
  # The chords of the vocabulary a key allows: the key's own chords by rank,
  # and V, V7, vii°, and vii°7 of each major or minor degree, with viiø7 of
  # the major ones. Every other chord is masked out; a mask reads better than
  # a penalty, which let a chord foreign to the key win on its notes alone.
  class Candidates
    # Rank 0 is a primary chord, 1 secondary, 2 rare, 3 applied. An applied
    # chord's degree is counted in the key of the degree it is applied to.
    Candidate = Data.define(:chord, :rank, :degree, :applied_to, :cost) do
      def applied? = !applied_to.nil?
    end

    APPLIED_RANK = 3

    # Semitones above the tonic to the degree rooted there.
    DEGREES = {
      major: {0 => 1, 2 => 2, 4 => 3, 5 => 4, 7 => 5, 9 => 6, 11 => 7}.freeze,
      minor: {0 => 1, 2 => 2, 3 => 3, 5 => 4, 7 => 5, 8 => 6, 10 => 7, 11 => 7}.freeze
    }.freeze

    # [semitones above the tonic, quality, rank]
    OWN = {
      major: [
        [0, :major_triad, 0], [5, :major_triad, 0], [7, :major_triad, 0], [7, :major_minor_seventh_chord, 0],
        [2, :minor_triad, 1], [9, :minor_triad, 1], [11, :diminished_triad, 1],
        [2, :minor_minor_seventh_chord, 1], [11, :half_diminished_seventh_chord, 1],
        [4, :minor_triad, 2], [9, :minor_minor_seventh_chord, 2], [4, :minor_minor_seventh_chord, 2],
        [11, :diminished_seventh_chord, 2]
      ].freeze,
      minor: [
        [0, :minor_triad, 0], [5, :minor_triad, 0], [7, :major_triad, 0], [7, :major_minor_seventh_chord, 0],
        [2, :diminished_triad, 1], [8, :major_triad, 1], [3, :major_triad, 1], [11, :diminished_triad, 1],
        [2, :half_diminished_seventh_chord, 1], [11, :diminished_seventh_chord, 1],
        [10, :major_triad, 2], [7, :minor_triad, 2], [5, :major_triad, 2],
        [5, :minor_minor_seventh_chord, 2], [0, :minor_minor_seventh_chord, 2], [7, :minor_minor_seventh_chord, 2]
      ].freeze
    }.freeze

    # The degrees a chord may be applied to, those with a major or minor
    # triad of the key on them, by their semitones above the tonic.
    TARGETS = {
      major: {"ii" => 2, "iii" => 4, "IV" => 5, "V" => 7, "vi" => 9}.freeze,
      minor: {"III" => 3, "iv" => 5, "V" => 7, "VI" => 8, "VII" => 10}.freeze
    }.freeze

    # [semitones above the degree applied to, quality, degree in its key]
    APPLIED = [
      [7, :major_triad, 5], [7, :major_minor_seventh_chord, 5],
      [11, :diminished_triad, 7], [11, :diminished_seventh_chord, 7], [11, :half_diminished_seventh_chord, 7]
    ].freeze
    APPLIED_TO_MINOR = APPLIED.reject { |_, quality| quality == :half_diminished_seventh_chord }.freeze

    MASKED = -100.0

    attr_reader :key

    def self.for(key)
      @for ||= {}
      @for[key.name] ||= new(key)
    end

    def initialize(key)
      @key = key
    end

    # The candidate a chord is, or nil outside the key.
    def [](chord) = table[chord]

    def include?(chord) = table.key?(chord)

    # One for each of ChordVocabulary.chords, in its order; nil outside the key.
    def by_index
      @by_index ||= HeadMusic::Analysis::ChordVocabulary.chords.map { |chord| table[chord] }.freeze
    end

    # A score for each of ChordVocabulary.chords, in its order, from a beat's
    # twelve weights and its bass.
    def scores(weights, bass_number: nil, bass_weight: 0.0)
      fit = Fit.new(weights, bass_number: bass_number, bass_weight: bass_weight)
      by_index.map { |candidate| candidate ? fit.score(candidate) : MASKED }
    end

    private

    # A chord of the key that could also be applied is the key's own.
    def table
      @table ||= (applied + own).to_h { |candidate| [candidate.chord, candidate] }.freeze
    end

    def mode = key.minor? ? :minor : :major

    def tonic_number = key.tonic_spelling.pitch_class.to_i

    def scale_numbers
      @scale_numbers ||= DEGREES.fetch(mode).keys.map { |step| (tonic_number + step) % 12 }
    end

    def own
      OWN.fetch(mode).map { |step, quality, rank| candidate(step, quality, rank, DEGREES.fetch(mode).fetch(step)) }
    end

    def applied
      TARGETS.fetch(mode).flat_map do |numeral, step|
        ((numeral == numeral.upcase) ? APPLIED : APPLIED_TO_MINOR).map do |above, quality, degree|
          candidate(step + above, quality, APPLIED_RANK, degree, numeral)
        end
      end
    end

    def candidate(step, quality, rank, degree, applied_to = nil)
      chord = HeadMusic::Analysis::ChordVocabulary.chord(tonic_number + step, quality)
      Candidate.new(chord, rank, degree, applied_to, cost(chord, rank))
    end

    # What a chord pays before a note is heard: for its rank, for being a
    # seventh chord, and for each member outside the key's scale.
    def cost(chord, rank)
      numbers = chord.pitch_class_numbers
      TUNING[:rank_costs][rank] +
        (chord.seventh? ? TUNING[:seventh_chord_cost] : 0.0) +
        TUNING[:chromatic_member_cost] * (numbers - scale_numbers).length
    end
  end
end
