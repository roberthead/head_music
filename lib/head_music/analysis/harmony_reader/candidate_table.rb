class HeadMusic::Analysis::HarmonyReader
  class Candidates
    # Builds a key's candidates, each with its cost and its evidence.
    class Table
      APPLIED_RANK = 3
      TRITONE = 6
      LEADING_TONE = 7

      # Semitones above the tonic to the degree there, both forms of the
      # sixth and seventh in minor: the raised sixth of the melodic minor is
      # the third of IV (Kennan, p. 21, Example 6) and no sign of a chord
      # applied to VII.
      DEGREES = {
        major: {0 => 1, 2 => 2, 4 => 3, 5 => 4, 7 => 5, 9 => 6, 11 => 7}.freeze,
        minor: {0 => 1, 2 => 2, 3 => 3, 5 => 4, 7 => 5, 8 => 6, 9 => 6, 10 => 7, 11 => 7}.freeze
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

      def initialize(key)
        @key = key
        @mode = key.minor? ? :minor : :major
        @tonic_number = key.tonic_spelling.pitch_class.to_i
      end

      # A chord of the key that could also be applied is the key's own.
      def to_h
        (applied + own).to_h { |candidate| [candidate.chord, candidate] }.freeze
      end

      def scale_numbers
        @scale_numbers ||= DEGREES.fetch(@mode).keys.map { |step| (@tonic_number + step) % 12 }
      end

      private

      def own
        OWN.fetch(@mode).map { |step, quality, rank| candidate(step, quality, rank, DEGREES.fetch(@mode).fetch(step)) }
      end

      def applied
        TARGETS.fetch(@mode).flat_map do |numeral, step|
          ((numeral == numeral.upcase) ? APPLIED : APPLIED_TO_MINOR).map do |above, quality, degree|
            candidate(step + above, quality, APPLIED_RANK, degree, numeral)
          end
        end
      end

      def candidate(step, quality, rank, degree, applied_to = nil)
        chord = HeadMusic::Analysis::ChordVocabulary.chord(@tonic_number + step, quality)
        numeral = HeadMusic::Analysis::RomanNumeral.new(degree: degree, quality: quality, key: @key, applied_to: applied_to)
        Candidate.new(chord, rank, numeral, cost(chord, rank), applied_to ? evidence(chord, degree) : [])
      end

      # Any member outside the scale, with the root of a leading tone chord,
      # which is the leading tone; for a chord with none, its tritone.
      def evidence(chord, degree)
        numbers = chord.pitch_class_numbers
        chromatic = numbers - scale_numbers
        return numbers.combination(2).select { |low, high| (high - low) % 12 == TRITONE }.first(1) if chromatic.empty?

        chromatic.map { |number| (degree == LEADING_TONE) ? [numbers.first, number].uniq : [number] }
      end

      # What a chord pays before a note is heard: for its rank, for being a
      # seventh chord, and for each member outside the key's scale.
      def cost(chord, rank)
        TUNING[:rank_costs][rank] +
          (chord.seventh? ? TUNING[:seventh_chord_cost] : 0.0) +
          TUNING[:chromatic_member_cost] * (chord.pitch_class_numbers - scale_numbers).length
      end
    end
  end
end
