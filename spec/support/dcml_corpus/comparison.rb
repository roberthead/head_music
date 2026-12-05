module DCMLCorpus
  # A movement's beats as HarmonyReader reads them, each beside the label in
  # force at its start.
  class Comparison
    TRIADS = {
      major_minor_seventh_chord: :major_triad, minor_minor_seventh_chord: :minor_triad,
      half_diminished_seventh_chord: :diminished_triad, diminished_seventh_chord: :diminished_triad
    }.freeze

    # One beat. Its kind is :unlabelled before the first label, :pedal under
    # a pedal point, :outside when the label is no chord of the reader's
    # vocabulary, :changing when another chord begins inside the beat, and
    # :compared otherwise, the first that applies.
    #
    # Two chords are the same by `same_chord?` on root, quality, and bass,
    # whatever key each is named in, and by `same_triad?` on root and triad,
    # so V against V7 is no difference. They are the same by `same_numeral?`
    # on degree, quality, inversion, and the degree applied to, each in its
    # own key, with the roots one pitch class.
    Row = Data.define(:stem, :beat, :harmony, :label, :later) do
      delegate :chord, :named?, to: :harmony

      def kind
        return :unlabelled unless label
        return :pedal if label.pedal?
        return :outside unless label.in_vocabulary?

        (later.all? { |other| other.same_chord?(label) }) ? :compared : :changing
      end

      def compared? = kind == :compared

      def same_root? = chord.pitch_class_numbers.first == label.root_pitch_class

      def same_bass? = chord.pitch_class_numbers[chord.inversion] == label.bass_pitch_class

      def same_chord? = same_root? && same_bass? && chord.quality == label.quality

      def same_triad? = same_root? && TRIADS.fetch(chord.quality, chord.quality) == TRIADS.fetch(label.quality, label.quality)

      def same_numeral? = same_root? && parts(chord) == parts(label)

      # Why a named beat is no `same_numeral?`: the annotators' cadential
      # V(64) read as a six-four chord on the tonic; a chord they count in a
      # tonicized key, such as IV/III, read in that key; the same chord
      # under any other numeral; or another chord.
      def difference
        return if same_numeral?
        return :cadential_six_four if cadential_six_four?
        return :key_reading if key_reading?

        same_chord? ? :other_numeral : :other_chord
      end

      private

      def parts(numeral) = [numeral.degree, numeral.quality, numeral.inversion, numeral.applied_to]

      def cadential_six_four?
        label.cadential_six_four? && chord.inversion == 2 && !chord.seventh? && same_bass? &&
          chord.pitch_class_numbers.first == (label.bass_pitch_class + 5) % 12
      end

      def key_reading?
        return false if label.applied_to.nil? || label.dominant? || chord.applied?

        Comparison.same_key?(chord.key, label.tonicized_key) && parts(chord).first(3) == parts(label).first(3)
      end
    end

    def self.same_key?(key, other)
      key.minor? == other.minor? && key.tonic_spelling.pitch_class.to_i == other.tonic_spelling.pitch_class.to_i
    end

    # Counts over rows: each kind; of the compared, the :silent, the :named,
    # the :ambiguous, and the :chosen, which hold a chord whether named or
    # ambiguous; of the chosen, :chosen_same_triad; and of the named,
    # :same_chord, :same_triad, :same_numeral, and each difference.
    def self.tally(rows)
      rows.each_with_object(Hash.new(0)) do |row, counts|
        counts[:beats] += 1
        counts[row.kind] += 1
        next unless row.compared?

        counts[:silent] += 1 if row.harmony.silent?
        next unless row.chord

        counts[:chosen] += 1
        counts[:chosen_same_triad] += 1 if row.same_triad?
        next counts[:ambiguous] += 1 unless row.named?

        counts[:named] += 1
        %i[same_chord same_triad same_numeral].each { |measure| counts[measure] += 1 if row.public_send(:"#{measure}?") }
        counts[row.difference] += 1 if row.difference
      end
    end

    def self.share(counts, part, whole)
      counts[whole].zero? ? 0.0 : counts[part].fdiv(counts[whole])
    end

    def initialize(stem, reader, labels)
      @stem = stem
      @reader = reader
      @labels = labels
    end

    def rows
      @reader.harmonies.map do |harmony|
        beat = @reader.beats.at(harmony.position)
        Row.new(
          stem: @stem, beat: beat, harmony: harmony,
          label: @labels.reverse_each.find { |label| label.position <= beat.position },
          later: @labels.select { |label| label.position > beat.position && label.position < beat.next_position }
        )
      end
    end
  end
end
