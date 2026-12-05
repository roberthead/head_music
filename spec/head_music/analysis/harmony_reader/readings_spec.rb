require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Readings do
  subject(:readings) { described_class.new(HeadMusic::Analysis::HarmonyReader::Evidence.new(beats), keys) }

  def chord(root_number, quality)
    HeadMusic::Analysis::ChordVocabulary.chord(root_number, quality)
  end

  let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:upper\ne2 z d|^c4|]\nV:lower\nC2 z G,|A,4|]\n") }
  let(:beats) { HeadMusic::Analysis::HarmonyReader::Beats.new(flow) }
  let(:keys) { {1 => HeadMusic::Rudiment::Key.get("C major"), 2 => HeadMusic::Rudiment::Key.get("D minor")} }
  let(:vocabulary) { HeadMusic::Analysis::ChordVocabulary.chords }

  describe "the scores" do
    it "scores each of the 84 chords in each beat, and nothing in a silent beat" do
      expect(readings.scores.map { |scores| scores&.length }).to eq [84, 84, nil, 84, 84, 84, 84, 84]
    end

    it "scores a beat against the candidates of its bar's key" do
      a_major = vocabulary.index(chord(9, :major_triad))
      masked = HeadMusic::Analysis::HarmonyReader::Candidates::MASKED
      expect(readings.scores_in(beats[4])[a_major]).to be > 1
      expect(readings.scores_in(beats[0])[vocabulary.index(chord(0, :minor_triad))]).to eq masked
      expect(readings.scores_in(beats[4])[vocabulary.index(chord(6, :major_triad))]).to eq masked
    end

    it "gives the lower voice's note to the chord whose root it is" do
      c_major, a_minor = [chord(0, :major_triad), chord(9, :minor_triad)].map { |chord| readings.scores_in(beats[0])[vocabulary.index(chord)] }
      expect((c_major - a_minor).round(4)).to eq 0.53
    end
  end

  describe "the readings" do
    it "is a reading for each beat, and none for a silent beat" do
      expect(readings.to_a.map { |reading| reading&.chord }).to eq [
        chord(0, :major_triad), chord(0, :major_triad), nil, chord(7, :major_triad),
        chord(9, :major_triad), chord(9, :major_triad), chord(9, :major_triad), chord(9, :major_triad)
      ]
    end

    it "is none for a flow in which nothing sounds" do
      silent = HeadMusic::Analysis::HarmonyReader::Beats.new(HeadMusic::Content::Flow.new)
      expect(described_class.new(HeadMusic::Analysis::HarmonyReader::Evidence.new(silent), keys).to_a).to eq []
    end
  end
end
