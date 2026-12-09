require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::FrameWithTonicChords do
  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  it "declares a violation for each end" do
    expect(described_class.violation_keys.length).to eq 2
  end

  describe "the opening chords of Example 1-77 (p. 32)" do
    {
      "the tonic tripled" => %w[c C C], "the tonic doubled at the octave above" => %w[c c C],
      "the fifth above a doubled tonic" => %w[G C C], "the fifth in the middle" => %w[c G C],
      "the third on top" => %w[E C C], "the third in the middle" => %w[c E C]
    }.each do |chord, (top, middle, bottom)|
      it "allows #{chord}" do
        flow = chord_flow("#{top}|B|c|]", "#{middle}|D|C|]", "#{bottom}|G,|C,|]")
        expect(chord_marks(described_class, flow)).to be_empty
      end
    end

    it "allows the complete chord with the third on top (Example 1-83)" do
      expect(book_marks(described_class, "1-83")).to be_empty
    end
  end

  describe "a first chord at fault" do
    def first_chord_marks(top, middle, bottom)
      chord_marks(described_class, chord_flow("#{top}|B|c|]", "#{middle}|D|C|]", "#{bottom}|G,|C,|]"))
    end

    it "is marked without the tonic in the lowest voice" do
      expect(first_chord_marks("d", "B", "G")).to eq [%w[G4 B4 D5]]
    end

    it "is marked for a doubled fifth" do
      expect(first_chord_marks("g", "G", "C")).to eq [%w[C4 G4 G5]]
    end

    it "is marked for a doubled third" do
      expect(first_chord_marks("e", "E", "C")).to eq [%w[C4 E4 E5]]
    end

    it "is marked for a sixth above the tonic (pp. 27 and 29)" do
      expect(first_chord_marks("a", "E", "C")).to eq [%w[C4 E4 A5]]
    end

    it "reports the opening" do
      flow = chord_flow("a|B|c|]", "E|D|C|]", "C|G,|C,|]")
      expect(chord_assessment(described_class, flow).violation_key).to eq described_class.violation_key
    end
  end

  describe "the last chord" do
    %w[1-78a 1-78b 1-78c 1-79a 1-79b 1-79c 1-79d 1-80a 1-80b 1-80c 1-80d].each do |label|
      it "is allowed as Example #{label} ends, where only the chord before it is no opening (pp. 33-34)" do
        expect(chord_mark_bars(described_class, salzer_schachter_three_part_example(label))).to eq [1]
      end
    end

    it "is marked as a 6/3" do
      flow = chord_flow("E|d|c|]", "C|B|G|]", "C,|G,|E,|]")
      expect(chord_marks(described_class, flow)).to eq [%w[E3 G4 C5]]
    end

    it "is marked for a doubled third" do
      flow = chord_flow("E|d|e|]", "C|B|E|]", "C,|G,|C,|]")
      expect(chord_marks(described_class, flow)).to eq [%w[C3 E4 E5]]
    end

    it "reports the close when the opening stands" do
      flow = chord_flow("E|d|e|]", "C|B|E|]", "C,|G,|C,|]")
      expect(chord_assessment(described_class, flow).violation_key).to eq described_class::CLOSING_VIOLATION_KEY
    end
  end

  it "reads the tonic from the mode (Example 1-84d, in D dorian)" do
    expect(book_marks(described_class, "1-84d")).to be_empty
  end

  it "marks a single chord once" do
    expect(chord_marks(described_class, chord_flow("c|]", "G|]", "E|]")).length).to eq 1
  end
end
