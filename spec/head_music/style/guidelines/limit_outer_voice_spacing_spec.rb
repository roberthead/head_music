require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::LimitOuterVoiceSpacing do
  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  describe "outer voices closer than a fifth (p. 30)" do
    it "marks the outer notes of a middle chord a fourth wide" do
      expect(chord_marks(described_class, chord_flow("G|F|G|]", "E|C|E|]", "C|C|C|]"))).to eq [%w[C4 F4]]
    end

    it "marks two voices a third apart" do
      expect(chord_marks(described_class, chord_flow("G|F|G|]", "C|D|C|]"))).to eq [%w[D4 F4]]
    end

    it "allows a fifth" do
      expect(chord_marks(described_class, chord_flow("G|A|G|]", "E|F|E|]", "C|D|C|]"))).to be_empty
    end

    it "allows a closer first and last chord, as Example 1-83 opens on a third" do
      expect(book_marks(described_class, "1-83")).to be_empty
    end

    it "reports the cramped spacing" do
      assessment = chord_assessment(described_class, chord_flow("G|F|G|]", "E|C|E|]", "C|C|C|]"))
      expect(assessment.violation_key).to eq described_class.violation_key
    end
  end

  describe "outer voices more than two octaves apart (p. 30)" do
    let(:flow) { chord_flow("g'|e'|c'|]", "c|B|c|]", "C,|D,|C,,|]") }

    it "marks the chord where neither outer voice is at its extreme" do
      expect(chord_marks(described_class, flow)).to eq [%w[D3 E6]]
    end

    it "reports the wide spacing" do
      expect(chord_assessment(described_class, flow).violation_key).to eq described_class::WIDE_VIOLATION_KEY
    end

    it "allows two octaves exactly" do
      expect(chord_marks(described_class, chord_flow("c|d|c|]", "G|B|G|]", "C,|D,|C,|]"))).to be_empty
    end

    it "allows the seventeenths of Example 1-84b, each with the bass on its lowest pitch or the top voice on its highest" do
      expect(book_marks(described_class, "1-84b")).to be_empty
    end

    it "allows the seventeenth of Example 1-84c, bar 6, at the top voice's high point" do
      expect(book_marks(described_class, "1-84c")).to be_empty
    end
  end

  it "shows a mark to the outer voices and not to the voice between them" do
    flow = chord_flow("G|F|G|]", "E|C|E|]", "C|C|C|]")
    item = HeadMusic::Style::GuideItem.new(described_class)
    expect(flow.voices.map { |voice| item.assess(voice, :primary).marks.length }).to eq [1, 0, 1]
  end
end
