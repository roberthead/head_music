require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::AvoidCrossRelations do
  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  it "marks the natural seventh in one voice before the raised seventh in another (p. 34)" do
    flow = chord_flow("f|d|g|]", "d|A|B|]", "B,|^F,|G,|]", key: "Gm")
    expect(chord_marks(described_class, flow)).to eq [%w[F5 F♯3]]
  end

  it "marks a chromatic step in one voice" do
    flow = chord_flow("d|d|d|]", "A|A|B|]", "F,|^F,|G,|]", key: "Gm")
    expect(chord_marks(described_class, flow)).to eq [%w[F3 F♯3]]
  end

  it "marks nothing where a bar lies between the two" do
    flow = chord_flow("f|g|a|g|]", "d|e|d|B|]", "B,|C|^F,|G,|]", key: "Gm")
    expect(chord_marks(described_class, flow)).to be_empty
  end

  it "marks no tone that two voices share" do
    expect(chord_marks(described_class, chord_flow("f|f|e|]", "A|c|c|]", "F,|A,|C|]"))).to be_empty
  end

  it "marks no tone tied from one chord into the next" do
    flow = chord_flow("^f-|^f|g|]", "A|d|d|]", "D|D|B,|]", key: "Gm")
    expect(chord_marks(described_class, flow)).to be_empty
  end

  it "marks each alteration among the chords of Example 1-62" do
    expect(book_marks(described_class, "1-62")).to eq [%w[F♯4 F4], %w[F4 F♯4], %w[B♭4 B4], %w[F♯4 F4]]
  end

  it "marks nothing in the book's exercises in minor" do
    expect(%w[1-73 1-84a 1-84b 1-84c].flat_map { |label| book_marks(described_class, label) }).to be_empty
  end

  it "shows the mark to the voices that hold the two tones" do
    flow = chord_flow("f|d|g|]", "d|A|B|]", "B,|^F,|G,|]", key: "Gm")
    item = HeadMusic::Style::GuideItem.new(described_class)
    expect(flow.voices.map { |voice| item.assess(voice, :primary).marks.length }).to eq [1, 0, 1]
  end
end
