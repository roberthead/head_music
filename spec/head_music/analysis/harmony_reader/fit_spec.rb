require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Fit do
  def chord(root, quality)
    HeadMusic::Analysis::ChordVocabulary.chord(HeadMusic::Rudiment::Spelling.get(root).pitch_class.to_i, quality)
  end

  def weights_of(spellings)
    spellings.each_with_object(Array.new(12, 0.0)) do |(spelling, weight), weights|
      weights[HeadMusic::Rudiment::Spelling.get(spelling).pitch_class.to_i] = weight
    end
  end

  def score(root, quality, spellings, **bass)
    described_class.new(weights_of(spellings), **bass).score(candidates[chord(root, quality)]).round(4)
  end

  let(:candidates) { HeadMusic::Analysis::HarmonyReader::Candidates.for(HeadMusic::Rudiment::Key.get("C major")) }

  it "is the weight a chord matches" do
    expect(score("C", :major_triad, {"C" => 1.0, "E" => 0.5, "G" => 0.25})).to eq 1.75
  end

  it "is less by two fifths of the weight it leaves unmatched" do
    expect(score("C", :major_triad, {"C" => 1.0, "E" => 0.5, "G" => 0.25, "D" => 0.5})).to eq 1.55
  end

  it "is less again, by half as much more, for an unmatched note outside the key" do
    spellings = {"C" => 1.0, "E" => 0.5, "G" => 0.25, "B♭" => 0.5}
    expect(score("C", :major_triad, spellings, foreign: [1, 3, 6, 8, 10])).to eq 0.8
  end

  it "takes a note outside the key into the applied chord that holds it" do
    spellings = {"C" => 1.0, "E" => 0.5, "G" => 0.25, "B♭" => 0.15}
    scores = %i[major_triad major_minor_seventh_chord].map { |quality| score("C", quality, spellings, foreign: [1, 3, 6, 8, 10]) }
    expect(scores.first).to be < scores.last
  end

  it "is less by what the chord costs in its key" do
    expect(score("D", :minor_triad, {"D" => 1.0, "F" => 1.0, "A" => 1.0})).to eq 2.92
  end

  describe "a member not sounding" do
    it "costs a fifth of a note for the root or the third" do
      expect([score("C", :major_triad, {"E" => 1.0, "G" => 1.0}), score("C", :major_triad, {"C" => 1.0, "G" => 1.0})]).to eq [1.8, 1.8]
    end

    it "costs half as much for the fifth" do
      expect(score("C", :major_triad, {"C" => 1.0, "E" => 1.0})).to eq 1.9
    end

    it "so reads a third as the root and third of a triad, not its third and fifth" do
      third = {"C" => 1.0, "E" => 1.0}
      expect(score("C", :major_triad, third)).to be > score("A", :minor_triad, third) + 0.08
    end
  end

  describe "a seventh chord" do
    let(:triad) { {"G" => 1.0, "B" => 1.0, "D" => 1.0} }

    it "needs its seventh sounding" do
      expect(score("G", :major_minor_seventh_chord, triad)).to be < score("G", :major_triad, triad) - 5
    end

    it "needs more of it than a passing sixteenth gives" do
      passing = triad.merge("F" => 0.04)
      expect(score("G", :major_minor_seventh_chord, passing)).to be < score("G", :major_triad, passing) - 5
    end

    it "is read when the seventh has weight" do
      sounding = triad.merge("F" => 0.5)
      expect(score("G", :major_minor_seventh_chord, sounding)).to eq (score("G", :major_triad, sounding) + 0.5 + 0.2 - 0.05).round(4)
    end
  end

  describe "the bass" do
    let(:third) { {"C" => 1.0, "E" => 1.0} }

    it "favors the chord whose root it is, by its weight" do
      expect([score("C", :major_triad, third, bass_number: 0, bass_weight: 1.0), score("C", :major_triad, third, bass_number: 0, bass_weight: 0.5)]).to eq [2.3, 2.1]
    end

    it "favors a little the chord whose third it is" do
      expect(score("C", :major_triad, third, bass_number: 4, bass_weight: 1.0)).to eq 1.95
    end

    it "costs the triad whose fifth it is, a six-four, by its weight" do
      expect([score("C", :major_triad, third, bass_number: 7, bass_weight: 1.0), score("C", :major_triad, third, bass_number: 7, bass_weight: 0.5)]).to eq [1.75, 1.825]
    end

    it "does nothing for the seventh chord whose fifth or seventh it is, or that it is foreign to" do
      seventh = {"G" => 1.0, "B" => 1.0, "F" => 1.0}
      plain = score("G", :major_minor_seventh_chord, seventh)
      expect([2, 5, 0].map { |number| score("G", :major_minor_seventh_chord, seventh, bass_number: number, bass_weight: 1.0) }).to eq [plain, plain, plain]
    end

    it "does nothing without a bass" do
      expect(score("C", :major_triad, third, bass_number: nil, bass_weight: 0.0)).to eq 1.9
    end
  end
end
