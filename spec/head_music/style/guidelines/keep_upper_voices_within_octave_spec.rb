require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::KeepUpperVoicesWithinOctave do
  it "is a weak preference, a general rule that voice leading may override (p. 30)" do
    expect(described_class.strength).to eq :weak
  end

  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  it "excuses the tenth reached by the top voice rising as the middle falls (p. 31, Example 1-70)" do
    expect(book_marks(described_class, "1-70")).to be_empty
  end

  it "excuses the chord so entered and marks those that keep the spacing (Example 1-84b, bars 5 to 7)" do
    expect(book_marks(described_class, "1-84b")).to eq [%w[G3 C5], %w[B♭3 D5]]
  end

  it "marks a wide spacing reached by both voices rising" do
    expect(chord_marks(described_class, chord_flow("c|c'|g|]", "G|A|e|]", "C|F|C|]"))).to eq [%w[A4 C6]]
  end

  it "marks a wide spacing reached by the top voice leaping over a middle voice that holds" do
    expect(chord_marks(described_class, chord_flow("e|e'|e|]", "c-|c|c|]", "C|A,|C|]"))).to eq [%w[C5 E6]]
  end

  it "marks a spacing already wide that widens the same way" do
    expect(chord_marks(described_class, chord_flow("c|c'|d'|g|]", "c|A|G|e|]", "C|F|B,|C|]"))).to eq [%w[G4 D6]]
  end

  it "marks a wide spacing in the first chord" do
    expect(book_marks(described_class, "1-75c")).to eq [%w[C4 E5]]
  end

  it "allows an octave" do
    expect(chord_marks(described_class, chord_flow("c|d|c|]", "C|D|E|]", "C,|B,,|C,|]"))).to be_empty
  end

  it "allows the middle voice more than an octave above the bass" do
    expect(chord_marks(described_class, chord_flow("g|a|g|]", "e|f|e|]", "C,|D,|C,|]"))).to be_empty
  end

  it "marks nothing between two voices alone" do
    expect(chord_marks(described_class, chord_flow("g'|a'|g'|]", "C,|D,|C,|]"))).to be_empty
  end

  it "shows the mark to the upper voices and not to the bass" do
    flow = salzer_schachter_three_part_example("1-84b")
    item = HeadMusic::Style::GuideItem.new(described_class)
    expect(flow.voices.map { |voice| item.assess(voice, :primary).marks.length }).to eq [2, 2, 0]
  end
end
