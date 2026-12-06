require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Lines do
  subject(:lines) { described_class.new(HeadMusic::Analysis::HarmonyReader::Beats.new(flow)) }

  def flow_for(upper, lower = nil)
    voices = {upper: upper, lower: lower}.compact.map { |name, line| "V:#{name}\n#{line}\n" }.join
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\n#{voices}")
  end

  def steps(voice)
    voice.notes.map { |note| lines.steps_around(note) }
  end

  let(:upper) { flow.voices.first }

  describe "the steps around a note" do
    context "with a line of steps and leaps" do
      let(:flow) { flow_for("c d e g|c' b a2|]") }

      it "counts the neighbors a step away, a whole step or a half" do
        expect(steps(upper)).to eq [1, 2, 1, 0, 1, 2, 1]
      end
    end

    context "with a pitch repeated" do
      let(:flow) { flow_for("c e e e|f a a g|]") }

      it "looks beyond the repetitions to the notes around them" do
        expect(steps(upper)).to eq [0, 1, 1, 1, 1, 1, 1, 1]
      end
    end

    context "with a rest in the line" do
      let(:flow) { flow_for("c d z e|f4|]") }

      it "ends the phrase at the rest, so no step is heard across it" do
        expect(steps(upper)).to eq [1, 1, 1, 1]
      end
    end

    context "with two voices" do
      let(:flow) { flow_for("c e g c'|]", "D2 E2|]") }

      it "reads each voice's line apart from the other's" do
        expect(flow.voices.map { |voice| steps(voice) }).to eq [[0, 0, 0, 0], [1, 1]]
      end
    end

    context "with a chord" do
      let(:flow) { flow_for("[ce]2 f2|]") }

      it "takes the chord's top note as the line's" do
        expect([lines.number(upper.notes.first), steps(upper)]).to eq [76, [1, 1]]
      end
    end
  end

  describe "the note following a note" do
    let(:flow) { flow_for("c d z e|f4|]") }

    it "is the next of its phrase, and none across a rest or at the end" do
      expect(upper.notes.map { |note| lines.following(note) }).to eq [upper.notes[1], nil, upper.notes[3], nil]
    end
  end

  describe "the lower voice" do
    it "is the voice whose notes are lowest on average" do
      flow = flow_for("c2 C,2|e4|]", "C2 E2|C4|]")
      expect(described_class.new(HeadMusic::Analysis::HarmonyReader::Beats.new(flow)).lower_voice).to equal flow.voices.last
    end

    it "is whichever voice that is, wherever the flow lists it" do
      flow = flow_for("C4|]", "c4|]")
      expect(described_class.new(HeadMusic::Analysis::HarmonyReader::Beats.new(flow)).lower_voice).to equal flow.voices.first
    end

    it "is no voice when only one sounds" do
      flows = [flow_for("c4|]"), flow_for("c4|]", "z4|]"), HeadMusic::Content::Flow.new]
      expect(flows.map { |flow| described_class.new(HeadMusic::Analysis::HarmonyReader::Beats.new(flow)).lower_voice }).to eq [nil, nil, nil]
    end
  end
end
