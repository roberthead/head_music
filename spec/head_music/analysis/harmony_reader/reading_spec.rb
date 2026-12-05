require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Reading do
  def chord(root, quality)
    HeadMusic::Analysis::ChordVocabulary.chord(root, quality)
  end

  def totals(given)
    Array.new(84, -100.0).tap do |totals|
      given.each { |(root, quality), total| totals[HeadMusic::Analysis::ChordVocabulary.chords.index(chord(root, quality))] = total }
    end
  end

  it "chooses the chord with the best total, and the next as its rival" do
    reading = described_class.from(totals([0, :major_triad] => 2.0, [9, :minor_triad] => 1.5, [5, :major_triad] => 1.0))
    expect(reading).to have_attributes(chord: chord(0, :major_triad), rival: chord(9, :minor_triad), margin: 0.5)
  end

  it "takes no chord on the same root and triad for a rival, so V against V7 is none" do
    reading = described_class.from(totals([7, :major_minor_seventh_chord] => 2.0, [7, :major_triad] => 1.95, [0, :major_triad] => 1.0))
    expect(reading).to have_attributes(chord: chord(7, :major_minor_seventh_chord), rival: chord(0, :major_triad), margin: 1.0)
  end

  it "counts a diminished triad and the seventh chords built on it as one harmony" do
    reading = described_class.from(
      totals([11, :diminished_triad] => 2.0, [11, :half_diminished_seventh_chord] => 1.9, [11, :diminished_seventh_chord] => 1.8, [7, :major_triad] => 1.5)
    )
    expect(reading.rival).to eq chord(7, :major_triad)
  end

  it "takes another triad on the same root for a rival" do
    reading = described_class.from(totals([0, :major_triad] => 2.0, [0, :minor_triad] => 1.9, [0, :minor_minor_seventh_chord] => 1.95))
    expect(reading).to have_attributes(rival: chord(0, :minor_minor_seventh_chord), margin: be_within(1e-9).of(0.05))
  end

  it "gives a tie to the chord earlier in the vocabulary, and a margin of nothing" do
    reading = described_class.from(totals([7, :major_triad] => 1.0, [0, :major_triad] => 1.0))
    expect(reading).to have_attributes(chord: chord(0, :major_triad), rival: chord(7, :major_triad), margin: 0.0)
  end

  describe "chords of one function" do
    let(:given) { totals([11, :diminished_triad] => 2.0, [7, :major_minor_seventh_chord] => 1.95, [2, :minor_triad] => 1.0) }

    def functions(dominants)
      HeadMusic::Analysis::ChordVocabulary.chords.map { |chord| [:dominant, nil] if dominants.include?([chord.root_number, chord.quality]) }
    end

    it "are no rivals: vii° against V7 is none" do
      reading = described_class.from(given, functions([[11, :diminished_triad], [7, :major_minor_seventh_chord]]))
      expect(reading).to have_attributes(chord: chord(11, :diminished_triad), rival: chord(2, :minor_triad), margin: 1.0)
    end

    it "are rivals when only one of them has it" do
      reading = described_class.from(given, functions([[11, :diminished_triad]]))
      expect(reading.rival).to eq chord(7, :major_minor_seventh_chord)
    end

    it "are rivals when neither has one" do
      expect(described_class.from(given).rival).to eq chord(7, :major_minor_seventh_chord)
    end
  end

  describe "#ambiguous?" do
    def reading_with(margin, **given)
      described_class.new(chord: chord(0, :major_triad), rival: chord(7, :major_triad), margin: margin, **given)
    end

    it "is true when the rival is within fifteen hundredths of a note's weight" do
      expect([reading_with(0.0), reading_with(0.14)].map(&:ambiguous?)).to eq [true, true]
    end

    it "is false at that margin and beyond" do
      expect([reading_with(0.15), reading_with(1.0)].map(&:ambiguous?)).to eq [false, false]
    end

    it "is true whatever the margin when a note is foreign to the chord and the key" do
      expect(reading_with(1.0, foreign: true).ambiguous?).to be true
    end
  end
end
