require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::LimitConsecutiveIncompleteChords do
  it "is a weak preference, since the limit is a rule of thumb (p. 28)" do
    expect(described_class.strength).to eq :weak
  end

  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  it "marks the five incomplete chords of Example 1-73, bars 4 to 8 (p. 31)" do
    expect(chord_mark_bars(described_class, salzer_schachter_three_part_example("1-73"))).to eq [4]
  end

  it "covers every chord of the run with one mark" do
    expect(book_marks(described_class, "1-73").first.length).to eq 14
  end

  it "marks no exercise that keeps to two in a row (Example 1-83)" do
    expect(book_marks(described_class, "1-83")).to be_empty
  end

  context "with three incomplete chords in a row" do
    let(:flow) { chord_flow("e|e|f|c|d|c|]", "G|E|D|E|B|c|]", "C|C|D|C|G,|C|]") }

    it "marks the run" do
      expect(chord_mark_bars(described_class, flow)).to eq [2]
    end

    it "allows it when the maximum is raised" do
      expect(chord_marks(described_class, flow, maximum: 3)).to be_empty
    end

    it "marks two in a row when the maximum is lowered" do
      expect(chord_mark_bars(described_class, chord_flow("e|e|f|g|]", "G|E|D|c|]", "C|C|D|E|]"), maximum: 1)).to eq [2]
    end
  end

  it "counts the first and last chords in a run" do
    expect(chord_mark_bars(described_class, chord_flow("c|e|f|g|]", "E|E|D|c|]", "C|C|D|E|]"))).to eq [1]
  end

  it "marks two runs apart" do
    flow = chord_flow("c|e|f|g|e|f|e|]", "E|E|D|c|E|D|c|]", "C|C|D|E|C|D|C|]")
    expect(chord_mark_bars(described_class, flow)).to eq [1, 5]
  end

  it "names the maximum in its sentence" do
    expect(described_class.template_values({})).to include(count: 2)
  end
end
