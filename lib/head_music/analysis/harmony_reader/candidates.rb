class HeadMusic::Analysis::HarmonyReader
  # The chords of the vocabulary a key allows: the key's own chords by rank,
  # and V, V7, vii°, and vii°7 of each major or minor degree, with viiø7 of
  # the major ones. Every other chord is masked out; a mask reads better than
  # a penalty, which let a chord foreign to the key win on its notes alone.
  #
  # An applied chord is a candidate only in a beat that sounds its evidence:
  # "a chromatic note that is a raised pitch will often be found to work best
  # as the third of a secondary dominant, a lowered note as the seventh"
  # (Kennan, p. 55). A diatonic dyad implies none.
  #
  # A note's spelling settles which chord it can belong to: B D F A♭ is the
  # diminished seventh on B in whatever inversion, and no chord on G♯.
  class Candidates
    # Rank 0 is a primary chord, 1 secondary, 2 rare, 3 applied. +numeral+
    # names the chord in root position; an applied chord's degree is counted
    # in the key of the degree it is applied to. +evidence+ holds the sets of
    # pitch classes one of which must sound whole for the chord to be heard;
    # none for a chord of the key.
    Candidate = Data.define(:chord, :rank, :numeral, :cost, :evidence) do
      delegate :degree, :applied_to, :applied?, :spellings, to: :numeral

      def heard_in?(weights, sounding = [])
        spelled_by?(sounding) && (evidence.empty? || evidence.any? { |numbers| numbers.all? { |number| weights[number].positive? } })
      end

      def spelled_by?(sounding)
        sounding.all? { |spelling| spellings.include?(spelling) || !chord.include?(spelling.pitch_class.to_i) }
      end

      # V, V7, and the leading tone chords of one key are one harmony: the
      # tritone lies "within the dominant seventh harmony" (Kennan, p. 31).
      def function
        [:dominant, applied_to] if DOMINANTS.fetch(degree, []).include?(chord.quality)
      end
    end

    # The qualities of dominant function, by degree.
    DOMINANTS = {
      5 => %i[major_triad major_minor_seventh_chord].freeze,
      7 => %i[diminished_triad diminished_seventh_chord half_diminished_seventh_chord].freeze
    }.freeze
    RAISED_SIXTH = 9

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

    # Each candidate's function, in the same order.
    def functions
      @functions ||= by_index.map { |candidate| candidate&.function }.freeze
    end

    # A score for each of ChordVocabulary.chords, in its order, from a beat's
    # twelve weights, the spellings sounding in it, and its bass. A chord not
    # heard is masked too.
    def scores(weights, spellings: [], bass_number: nil, bass_weight: 0.0)
      fit = Fit.new(weights, bass_number: bass_number, bass_weight: bass_weight)
      by_index.map { |candidate| candidate&.heard_in?(weights, spellings) ? fit.score(candidate) : MASKED }
    end

    # Whether a note of some weight belongs neither to the chord nor to the
    # key, both forms of its sixth and seventh degrees counted in minor. Such
    # a beat holds a chord outside the vocabulary, or the key is misread.
    def foreign_to?(chord, weights)
      least = TUNING[:least_weight_of_a_foreign_note]
      weights.each_index.any? { |number| weights[number] >= least && !chord.include?(number) && !key_numbers.include?(number) }
    end

    private

    def builder
      @builder ||= Table.new(key)
    end

    def table
      @table ||= builder.to_h
    end

    def key_numbers
      @key_numbers ||= key.minor? ? builder.scale_numbers + [(key.tonic_spelling.pitch_class.to_i + RAISED_SIXTH) % 12] : builder.scale_numbers
    end
  end
end
