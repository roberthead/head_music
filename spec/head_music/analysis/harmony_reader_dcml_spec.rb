require "spec_helper"

# The reader against the annotators of the DCML English and French Suites,
# beat by beat over the sixteen movements in two voices. Run only when
# DCML_CORPUS names a local clone (see DCMLCorpus, and DCMLCorpus::Comparison
# for what each figure counts). The figures are recorded in
# user-stories/current/read-implied-harmony.md.
describe HeadMusic::Analysis::HarmonyReader, oracle: :dcml_corpus do
  # A floor a little under each measured share, part of whole, so that a
  # regression shows: 81.5% of the compared beats named, and of those the
  # same chord in 74.8%, the same triad in 85.1%, the same numeral in 45.6%.
  floors = {
    [:named, :compared] => 0.80,
    [:same_chord, :named] => 0.74,
    [:same_triad, :named] => 0.84,
    [:same_numeral, :named] => 0.45
  }.freeze

  def counts
    DCMLCorpus.tally(DCMLCorpus::MOVEMENTS.flat_map { |stem| DCMLCorpus.rows(stem, reader: described_class.new(DCMLCorpus.flow(stem))) })
  end

  DCMLCorpus::MOVEMENTS.each do |stem|
    it "reads #{stem} as two voices with no gap" do
      voices = DCMLCorpus.flow(stem).voices
      expect(voices.map(&:role)).to eq %w[upper lower]
      expect(voices.map(&:first_gap)).to eq [nil, nil]
    end
  end

  it "takes its home key from the global key of each movement" do
    homes = DCMLCorpus::MOVEMENTS.map { |stem| described_class.new(DCMLCorpus.flow(stem)).home.name }
    expect(homes.values_at(0, 1, 2, 7, 15)).to eq ["A minor", "G minor", "F major", "B minor", "E major"]
  end

  # A beat is left out of the measures when no label has begun, under a pedal
  # point, when its label is outside the vocabulary, or when another chord
  # begins inside it. None of these counts depends on the reader's chords.
  it "compares the beats that hold one chord of the vocabulary" do
    expect(counts.values_at(:beats, :unlabelled, :pedal, :outside, :changing, :compared)).to eq [1842, 6, 16, 17, 226, 1577]
  end

  it "names the beats, and the annotators' chords, at least as often as measured" do
    figures = counts

    aggregate_failures do
      floors.each { |(part, whole), floor| expect(DCMLCorpus::Comparison.share(figures, part, whole)).to be >= floor }
    end
  end
end
