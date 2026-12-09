require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::PreferImperfectOuterIntervals do
  it "is a weak preference, since the text says only that the imperfect should predominate (p. 31)" do
    expect(described_class.strength).to eq :weak
  end

  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  it "marks Example 1-73, six of whose eleven outer intervals are perfect (p. 31)" do
    expect(book_marks(described_class, "1-73")).to eq [%w[D3 D5 F3 C5 D3 D5 F3 F5 G3 G5 D3 D5]]
  end

  ["1-84d", "1-84d Fux"].each do |label|
    it "marks Example #{label}, by the same count" do
      expect(book_marks(described_class, label).length).to eq 1
    end
  end

  %w[1-82 1-83 1-84a 1-84b 1-84c].each do |label|
    it "marks nothing in Example #{label}" do
      expect(book_marks(described_class, label)).to be_empty
    end
  end

  it "marks the perfect intervals when they are half of all" do
    flow = chord_flow("g|f|g|c'|]", "E|A|c|E|]", "C,|D,|E,|C,|]")
    expect(chord_marks(described_class, flow)).to eq [%w[C3 G5 C3 C6]]
  end

  it "marks nothing when they are fewer than half" do
    flow = chord_flow("g|f|g|c'|]", "E|A|c|E|]", "E,|D,|E,|C,|]")
    expect(chord_marks(described_class, flow)).to be_empty
  end

  it "reads the highest and lowest notes of each chord, whichever voices hold them" do
    flow = chord_flow("G|f|g|c'|]", "g|A|c|E|]", "C,|D,|E,|C,|]")
    expect(chord_marks(described_class, flow)).to eq [%w[C3 G5 C3 C6]]
  end

  it "shows the mark to the voices that hold those notes" do
    flow = salzer_schachter_three_part_example("1-73")
    item = HeadMusic::Style::GuideItem.new(described_class)
    expect(flow.voices.map { |voice| item.assess(voice, :primary).marks.length }).to eq [1, 0, 1]
  end

  it "marks nothing in one voice alone, which has no outer interval" do
    expect(chord_marks(described_class, chord_flow("c|d|]"))).to be_empty
  end

  it "marks nothing in a flow without notes" do
    expect(chord_marks(described_class, chord_flow("z|z|]", "z|z|]"))).to be_empty
  end
end
