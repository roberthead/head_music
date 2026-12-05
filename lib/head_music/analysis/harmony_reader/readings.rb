class HeadMusic::Analysis::HarmonyReader
  # The reading of each beat: what every chord of the vocabulary scores in
  # it, from the beat's evidence and the candidates of the key in force in
  # its bar, and the chord the best path through the beats chooses there.
  # +keys+ answers a key for a bar number.
  class Readings
    def initialize(evidence, keys)
      @evidence = evidence
      @keys = keys
    end

    # A Reading for each beat; nil for a silent beat.
    def to_a
      ChordPath.new(scores, beats.map(&:strength)).totals.zip(beats).map { |totals, beat| totals && reading(totals, beat) }
    end

    # For each beat, a score for each of ChordVocabulary.chords; nil for a
    # silent beat.
    def scores
      beats.map { |beat| scores_in(beat) }
    end

    def scores_in(beat)
      return if beats.notes_in(beat).empty?

      candidates(beat).scores(
        @evidence.weights(beat), spellings: @evidence.spellings(beat),
        bass_number: @evidence.bass_number(beat), bass_weight: @evidence.bass_weight(beat)
      )
    end

    private

    def beats = @evidence.beats

    def candidates(beat) = Candidates.for(@keys[beat.bar_number])

    def reading(totals, beat)
      candidates = candidates(beat)
      reading = Reading.from(totals, candidates.functions)
      reading.with(foreign: candidates.foreign_to?(reading.chord, @evidence.weights(beat)))
    end
  end
end
