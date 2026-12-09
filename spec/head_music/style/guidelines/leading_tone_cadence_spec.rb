require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::LeadingToneCadence do
  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  {
    "1-78a" => "the diminished 6/3 with its added tone falling in the top voice",
    "1-78b" => "the diminished 6/3 with its added tone falling in the middle",
    "1-78c" => "the diminished 6/3 with its added tone rising in the middle",
    "1-79a" => "the 6/3 on the leading tone with the fifth tied over",
    "1-79b" => "the 6/3 on the leading tone with the fifth repeated",
    "1-79c" => "the 6/3 on the leading tone with a third falling in the top voice",
    "1-79d" => "the 6/3 on the leading tone with a third falling in the middle",
    "1-80a" => "the bass leaping a fifth down to the tonic",
    "1-80b" => "the bass leaping a fourth up to a unison",
    "1-80c" => "the upper voices closing on a unison",
    "1-80d" => "the upper voices closing on a unison above"
  }.each do |label, form|
    it "allows #{form} (pp. 33-34, Example #{label})" do
      expect(book_marks(described_class, label)).to be_empty
    end
  end

  describe "the book's exercises" do
    ["1-83", "1-84a", "1-84b", "1-84c", "1-84d", "1-84d Fux"].each do |label|
      it "allows the close of Example #{label}" do
        expect(book_marks(described_class, label)).to be_empty
      end
    end
  end

  def cadence_marks(top, middle, bottom, key: "C")
    chord_marks(described_class, chord_flow(top, middle, bottom, key: key))
  end

  it "marks an incomplete chord before the last, covering both chords" do
    expect(cadence_marks("B|c|]", "D|C|]", "D,|C,|]")).to eq [%w[D3 D4 B4 C3 C4 C5]]
  end

  it "marks a dissonant chord before the last: the diminished triad on the leading tone (p. 33)" do
    expect(cadence_marks("F|E|]", "D|C|]", "B,,|C,|]").length).to eq 1
  end

  it "marks a chord without the second degree" do
    expect(cadence_marks("B|c|]", "G|G|]", "E,|C,|]").length).to eq 1
  end

  it "marks a chord without the leading tone" do
    expect(cadence_marks("A|G|]", "F|E|]", "D,|C,|]").length).to eq 1
  end

  it "marks a leading tone that does not step to the tonic" do
    expect(cadence_marks("B|G|]", "D|C|]", "G,|C,|]").length).to eq 1
  end

  it "marks a leading tone that leaps to the tonic" do
    expect(cadence_marks("d|c|]", "B|C|]", "G,|C,|]").length).to eq 1
  end

  it "marks a second degree that does not step to the tonic" do
    expect(cadence_marks("d|g|]", "B|c|]", "G,|C,|]").length).to eq 1
  end

  it "marks a second degree that steps to the third" do
    expect(cadence_marks("d|e|]", "B|c|]", "G,|C,|]").length).to eq 1
  end

  it "marks a seventh degree left unraised in minor" do
    expect(cadence_marks("c|d|]", "G|A|]", "E,|D,|]", key: "Dm").length).to eq 1
  end

  it "allows the raised seventh in minor" do
    expect(cadence_marks("^c|d|]", "G|A|]", "E,|D,|]", key: "Dm")).to be_empty
  end

  describe "in Phrygian, where the half step lies above the final" do
    it "allows the natural seventh and the second degree stepping to the final" do
      expect(cadence_marks("d|e|]", "A|B|]", "F,|E,|]", key: "Ephr")).to be_empty
    end

    it "marks a raised seventh" do
      expect(cadence_marks("^d|e|]", "A|B|]", "F,|E,|]", key: "Ephr").length).to eq 1
    end
  end

  it "marks nothing in a single chord" do
    expect(cadence_marks("c|]", "G|]", "C|]")).to be_empty
  end
end
