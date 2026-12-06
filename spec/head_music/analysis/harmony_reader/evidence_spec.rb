require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Evidence do
  subject(:evidence) { described_class.new(beats) }

  def flow_for(upper, lower = nil, unit: "1/16")
    voices = {upper: upper, lower: lower}.compact.map { |name, line| "V:#{name}\n#{line}\n" }.join
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:#{unit}\nK:C\n#{voices}")
  end

  # The weights that are not zero, by pitch class number.
  def weights(beat)
    evidence.weights(beat).each_with_index.reject { |weight, _| weight.zero? }.to_h { |weight, number| [number, weight.round(4)] }
  end

  let(:beats) { HeadMusic::Analysis::HarmonyReader::Beats.new(flow) }
  let(:upper) { flow.voices.first }
  let(:lower) { flow.voices.last }

  describe "a note's weight" do
    context "when it lasts the beat" do
      let(:flow) { flow_for("c4 d4 e8|]") }

      it "is the whole beat, however the line moves" do
        expect(upper.notes.map { |note| evidence.weight(note, beats.at(note.position)) }).to eq [1.0, 1.0, 1.0]
      end

      it "is whole in every beat a longer note fills" do
        expect([evidence.weight(upper.notes.last, beats[2]), evidence.weight(upper.notes.last, beats[3])]).to eq [1.0, 1.0]
      end
    end

    context "when the line leaps to it and from it" do
      let(:flow) { flow_for("c2e2 g2c'2 e'8|]") }

      it "is its share of the beat on the beat, and two fifths of that inside it" do
        expect(upper.notes.first(4).map { |note| evidence.weight(note, beats.at(note.position)) }).to eq [0.5, 0.2, 0.5, 0.2]
      end
    end

    context "when the line steps to it or from it" do
      let(:flow) { flow_for("c2d2 g2c'2 e'8|]") }

      it "is three quarters of what a leap on both sides would give" do
        expect(upper.notes.first(3).map { |note| evidence.weight(note, beats.at(note.position)).round(4) }).to eq [0.375, 0.15, 0.5]
      end
    end

    context "when the line steps through it" do
      let(:flow) { flow_for("B2c2 d2e2 f2g2 a4|]") }

      it "is three fifths on the beat and two fifths inside it" do
        expect(upper.notes[2..3].map { |note| evidence.weight(note, beats.at(note.position)).round(4) }).to eq [0.3, 0.08]
      end

      it "makes a passing sixteenth a twenty-fifth of the beat" do
        flow = flow_for("c3d e4 g8|]")
        evidence = described_class.new(HeadMusic::Analysis::HarmonyReader::Beats.new(flow))
        expect(evidence.weight(flow.voices.first.notes[1], evidence.beats[0]).round(4)).to eq 0.04
      end
    end

    context "when it is held over from the beat before" do
      let(:flow) { flow_for("c6 g2 e8|]") }

      it "counts as sounding on the beat" do
        expect(evidence.weight(upper.notes.first, beats[1])).to eq 0.5
      end
    end
  end

  describe "a beat's weights" do
    let(:flow) { flow_for("c2e2 g2g2 z4 [ce]4|]", "C4 E2C2 z4 G,4|]") }

    it "gathers every voice's notes by pitch class" do
      expect(weights(beats[0])).to eq(0 => 1.5, 4 => 0.2)
    end

    it "adds the notes of one pitch class together" do
      expect(weights(beats[1])).to eq(7 => 0.7, 4 => 0.5, 0 => 0.2)
    end

    it "is nothing in a silent beat" do
      expect(evidence.weights(beats[2])).to eq Array.new(12, 0.0)
    end

    it "counts each note of a chord" do
      expect(weights(beats[3])).to eq(0 => 1.0, 4 => 1.0, 7 => 1.0)
    end
  end

  describe "a suspension" do
    let(:flow) { flow_for("e4 d6 c2 c4|]", "C8 E4 C4|]") }

    it "weighs as itself in the beat it is prepared in" do
      expect(weights(beats[1])).to eq(0 => 1.0, 2 => 1.0)
    end

    it "weighs as the note it resolves to in the beat it is suspended in" do
      expect(weights(beats[2])).to eq(0 => 0.65, 4 => 1.0)
    end

    it "gives the bass its resolution when the lower voice holds it" do
      evidence = described_class.new(HeadMusic::Analysis::HarmonyReader::Beats.new(flow_for("e8 d8|e16|]", "C12 B,4|C16|]")))
      expect([2, 3].map { |index| evidence.bass_number(evidence.beats[index]) }).to eq [11, 11]
    end
  end

  describe "the bass" do
    let(:flow) { flow_for("c4 C,4 z4 e4|g4 g4 e8|]", "C4 E4 z4 z4|B,2G,2 [G,D]4 C8|]") }

    it "is the lower voice's note on the beat" do
      expect([evidence.bass(beats[0]), evidence.bass_number(beats[0])]).to eq [lower.notes[0], 0]
    end

    it "is the lower voice's even where the upper voice dips beneath it" do
      expect(evidence.bass(beats[1])).to equal lower.notes[1]
    end

    it "is nothing when the lower voice rests, whatever the upper voice sounds" do
      expect([evidence.bass(beats[2]), evidence.bass(beats[3]), evidence.bass_number(beats[3])]).to eq [nil, nil, nil]
    end

    it "is the first of the lower voice's notes in the beat" do
      expect(evidence.bass_number(beats[4])).to eq 11
    end

    it "is the first that belongs to a chord, given one" do
      chord = HeadMusic::Analysis::ChordVocabulary.chord(0, :major_triad)
      expect([evidence.bass_number(beats[4], within: chord), evidence.bass_number(beats[0], within: chord)]).to eq [7, 0]
    end

    it "is nothing when no note of the lower voice belongs to the chord" do
      chord = HeadMusic::Analysis::ChordVocabulary.chord(5, :major_triad)
      expect(evidence.bass_number(beats[4], within: chord)).to be_nil
    end

    it "is a chord's lowest note" do
      expect(evidence.bass_number(beats[5])).to eq 7
    end

    it "is no voice's in a flow of one voice" do
      evidence = described_class.new(HeadMusic::Analysis::HarmonyReader::Beats.new(flow_for("c16|]")))
      expect([evidence.lower_voice, evidence.bass(evidence.beats[0]), evidence.bass_weight(evidence.beats[0])]).to eq [nil, nil, 0.0]
    end
  end

  describe "the bass's weight" do
    let(:flow) { flow_for("c4 c4 c4 c4|]", "C4 E2C2 FEDC z4|]") }

    it "is half again the bass note's own, and no more than one" do
      expect(beats.first(3).map { |beat| evidence.bass_weight(beat).round(4) }).to eq [1.0, 0.75, 0.2813]
    end

    it "is nothing without a bass" do
      expect(evidence.bass_weight(beats[3])).to eq 0.0
    end
  end
end
