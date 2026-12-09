require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::LimitSimilarMotionToPerfection do
  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  describe "between the outer voices, where the rule of two-part writing prevails (p. 32)" do
    it "marks similar motion into a fifth, covering both voices in both chords" do
      expect(chord_marks(described_class, chord_flow("e|a|]", "G|F|]", "C,|D,|]"))).to eq [%w[C3 E5 D3 A5]]
    end

    it "marks it between two voices alone" do
      expect(chord_marks(described_class, chord_flow("e|a|]", "C,|D,|]"))).to eq [%w[C3 E5 D3 A5]]
    end

    it "marks nothing where the voices move contrarily" do
      expect(chord_marks(described_class, chord_flow("b|a|]", "G|F|]", "C,|D,|]"))).to be_empty
    end

    it "marks nothing where one voice holds" do
      expect(chord_marks(described_class, chord_flow("a-|a|]", "G|F|]", "C,|D,|]"))).to be_empty
    end

    it "marks nothing where one voice strikes its pitch again" do
      expect(chord_marks(described_class, chord_flow("a|a|]", "G|F|]", "C,|D,|]"))).to be_empty
    end
  end

  describe "between an inner voice and an outer one (p. 32)" do
    %w[1-74a 1-74b].each do |label|
      it "allows it where the remaining outer voice moves contrarily (Example #{label})" do
        expect(book_marks(described_class, label)).to be_empty
      end
    end

    it "marks it where the remaining outer voice moves the same way (Example 1-84d, bars 9 to 10)" do
      expect(book_marks(described_class, "1-84d")).to eq [%w[D4 F4 A3 E4]]
    end

    it "marks nothing with Fux's bass, which the top voice offsets" do
      expect(book_marks(described_class, "1-84d Fux")).to be_empty
    end

    it "marks it where the remaining outer voice holds" do
      expect(chord_marks(described_class, chord_flow("e|e|]", "G|c|]", "E,|F,|]"))).to eq [%w[E3 G4 F3 C5]]
    end

    it "marks it between the top and middle voices where the top voice skips (Example 1-75a)" do
      expect(book_marks(described_class, "1-75a")).to eq [%w[E4 C5 F4 F5]]
    end

    it "marks the skip into a fifth as well (Example 1-75b)" do
      expect(book_marks(described_class, "1-75b")).to eq [%w[G4 B4 A4 E5]]
    end

    it "allows the progressions marked better, the top voice moving by step (Examples 1-75c and 1-75d)" do
      expect(%w[1-75c 1-75d].flat_map { |label| book_marks(described_class, label) }).to be_empty
    end
  end

  describe "at the close (pp. 33-34)" do
    %w[1-78a 1-78b 1-78c 1-79a 1-79b 1-79c 1-79d 1-80a 1-80b 1-80c 1-80d].each do |label|
      it "marks nothing in the cadence of Example #{label}" do
        expect(book_marks(described_class, label)).to be_empty
      end
    end

    it "marks outer voices moving into the last octave over a bass that steps" do
      expect(chord_marks(described_class, chord_flow("G|c|]", "D|E|]", "B,,|C,|]"))).to eq [%w[B2 G4 C3 C5]]
    end

    it "marks the bass's leap of a fifth into an octave before the last chord" do
      flow = chord_flow("d|c|e|]", "G|G|G|]", "G,|C,|C,|]")
      expect(chord_marks(described_class, flow)).to eq [%w[G3 D5 C3 C5]]
    end

    it "marks the bass's leap of a tritone into the last octave" do
      expect(chord_marks(described_class, chord_flow("B|c|]", "D|E|]", "^F,,|C,|]"))).to eq [%w[F♯2 B4 C3 C5]]
    end

    it "marks the bass's leap of a fifth into a last chord whose outer voices form a fifth" do
      expect(chord_marks(described_class, chord_flow("a|g|]", "d|e|]", "G,|C,|]"))).to eq [%w[G3 A5 C3 G5]]
    end
  end

  it "leaves the same perfect consonance twice in a row to the rule against parallels (Example 1-76b)" do
    expect(book_marks(described_class, "1-76b")).to be_empty
  end

  it "shows the mark to the two voices at fault" do
    flow = salzer_schachter_three_part_example("1-84d")
    item = HeadMusic::Style::GuideItem.new(described_class)
    expect(flow.voices.map { |voice| item.assess(voice, :primary).marks.length }).to eq [0, 1, 1]
  end
end
