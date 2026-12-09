require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::AvoidOpenFifthChords do
  it "is a weak preference, since the chord may stand in the middle very occasionally (p. 29)" do
    expect(described_class.strength).to eq :weak
  end

  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  context "with the fifth with doubling in a middle bar (p. 29, Example 1-64)" do
    it "marks it with the bass doubled" do
      expect(chord_marks(described_class, chord_flow("e|d|e|]", "c|A|c|]", "C|D|C|]"))).to eq [%w[D4 A4 D5]]
    end

    it "marks it with the fifth doubled" do
      expect(chord_marks(described_class, chord_flow("e|a|e|]", "c|A|c|]", "C|D|C|]"))).to eq [%w[D4 A4 A5]]
    end
  end

  it "marks nothing where it opens and closes the exercise" do
    expect(chord_marks(described_class, chord_flow("c|d|c|]", "G|F|G|]", "C|B,|C|]"))).to be_empty
  end

  it "marks no third or sixth with doubling (p. 29, Examples 1-65 and 1-66)" do
    expect(chord_marks(described_class, chord_flow("e|f|d|e|]", "c|D|B,|c|]", "C|D|D,|C|]"))).to be_empty
  end

  it "marks no tripled tone, which is another guideline's" do
    expect(book_marks(described_class, "1-63a")).to be_empty
  end

  it "marks no fifth between two voices alone" do
    expect(chord_marks(described_class, chord_flow("c|A|c|]", "C|D|C|]"))).to be_empty
  end

  it "marks no chord of Example 1-83" do
    expect(book_marks(described_class, "1-83")).to be_empty
  end
end
