require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::AvoidTripledTones do
  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  it "marks the tone tripled in a middle bar (p. 29, Example 1-63a)" do
    expect(book_marks(described_class, "1-63a")).to eq [%w[D4 D5 D5]]
  end

  it "marks nothing where the tone is tripled in the last bar (p. 29, Example 1-63b)" do
    expect(book_marks(described_class, "1-63b")).to be_empty
  end

  it "marks nothing where the tone is tripled in the first bar" do
    expect(chord_marks(described_class, chord_flow("c|d|c|]", "C|F|E|]", "C,|D,|C,|]"))).to be_empty
  end

  it "does not take two voices on one tone for three" do
    expect(chord_marks(described_class, chord_flow("c|d|c|]", "C|D|E|]"))).to be_empty
  end

  it "does not take a tone doubled for a tone tripled" do
    expect(chord_marks(described_class, chord_flow("c|d|c|]", "E|F|E|]", "C|D|C|]"))).to be_empty
  end
end
