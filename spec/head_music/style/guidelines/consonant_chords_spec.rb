require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::ConsonantChords do
  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  %w[1-52 1-53 1-56 1-57 1-62 1-64 1-65 1-66 1-68a 1-68b].each do |label|
    it "marks no chord of Example #{label}" do
      expect(book_marks(described_class, label)).to be_empty
    end
  end

  it "admits the diminished 6/3, whose tritone lies between the upper voices (p. 27, Example 1-58)" do
    expect(book_marks(described_class, "1-58")).to be_empty
  end

  it "marks the diminished triad in root position (p. 27, Example 1-54)" do
    expect(book_marks(described_class, "1-54")).to eq [%w[D4 F4 A♭4], %w[D4 A♭4 F5]]
  end

  it "marks the augmented triad (p. 27, Example 1-55)" do
    expect(book_marks(described_class, "1-55").length).to eq 2
  end

  it "marks a second or seventh between the upper voices, though each is consonant with the bass (p. 28, Example 1-59)" do
    expect(book_marks(described_class, "1-59")).to eq [%w[D4 A4 B4], %w[D4 B4 A5]]
  end

  it "marks the 6/3 of an augmented triad (p. 28, Example 1-60)" do
    expect(book_marks(described_class, "1-60").length).to eq 2
  end

  it "marks the 6/4, whose fourth stands on the bass (p. 28, Example 1-61)" do
    expect(book_marks(described_class, "1-61").length).to eq 4
  end

  it "marks the diminished triad in 6/4 position, its tritone on the bass" do
    expect(chord_marks(described_class, chord_flow("d|]", "B|]", "F|]"))).to eq [%w[F4 B4 D5]]
  end

  it "marks no chord of the book's exercises" do
    labels = ["1-83", "1-84a", "1-84b", "1-84c", "1-84d", "1-84d Fux"]
    expect(labels.flat_map { |label| book_marks(described_class, label) }).to be_empty
  end

  it "judges a fourth between two voices alone as a fourth on the bass" do
    expect(chord_marks(described_class, chord_flow("c|B|]", "G|G|]"))).to eq [%w[G4 C5]]
  end

  it "passes over a moment with a voice silent" do
    expect(chord_marks(described_class, chord_flow("c|c|]", "z|G|]", "G,|C|]"))).to be_empty
  end

  it "judges a tied note in each chord it sounds through" do
    expect(chord_mark_bars(described_class, chord_flow("e-|e|]", "c|B|]", "C|F|]"))).to eq [1]
  end
end
