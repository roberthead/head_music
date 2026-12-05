class HeadMusic::Analysis::HarmonyReader
  # The best path through the beats, read both ways: Viterbi over beats and
  # chords, as KeyFinder::KeyPath is over bars and keys. Moving to another
  # root costs more off the strong beats than on them, chords on one root are
  # free, and a silent beat carries the totals through. Linear in the beats.
  class ChordPath
    CHORDS_PER_ROOT = HeadMusic::Analysis::ChordVocabulary::QUALITIES.length

    # +scores+ holds, for each beat, a score for each of ChordVocabulary.chords
    # or nil when the beat is silent; +strengths+ each beat's Beat#strength.
    def initialize(scores, strengths)
      @scores = scores
      @strengths = strengths
    end

    # For each beat, the total of the best path through each chord there,
    # forward and backward together; nil for a silent beat.
    def totals
      forward = sweep(sounding)
      backward = sweep(sounding.reverse)
      @scores.each_with_index.map do |scores, beat|
        scores&.each_with_index&.map { |score, chord| forward[beat][chord] + backward[beat][chord] - score }
      end
    end

    private

    def sounding
      @sounding ||= @scores.each_index.select { |beat| @scores[beat] }
    end

    # The best total up to and including each beat, for every chord there.
    def sweep(order)
      reached = order.first(1).to_h { |beat| [beat, @scores[beat]] }
      order.each_cons(2) { |from, to| reached[to] = advance(reached[from], @scores[to], change_cost([from, to].max)) }
      reached
    end

    def advance(totals, scores, change_cost)
      moved = totals.max - change_cost
      stayed = totals.each_slice(CHORDS_PER_ROOT).map(&:max)
      scores.each_with_index.map { |score, chord| [stayed[chord / CHORDS_PER_ROOT], moved].max + score }
    end

    # A change is heard where the later beat begins, whichever way it is read.
    def change_cost(beat)
      TUNING[:root_change_cost] * TUNING[:root_change_scale].fetch(@strengths[beat], 1.0)
    end
  end
end
