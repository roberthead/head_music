require "spec_helper"

describe HeadMusic::Analysis::ChordVocabulary do
  def chord?(pitches)
    described_class.include?(pitches.split.map { |pitch| HeadMusic::Rudiment::Pitch.get(pitch) })
  end

  it "names its seven qualities as sonorities" do
    expect(HeadMusic::Analysis::Sonority.identifiers).to include(*described_class::QUALITIES)
  end

  describe ".chords" do
    it "holds every quality on every root" do
      expect(described_class.chords.map { |chord| [chord.root_number, chord.quality] })
        .to eq (0..11).to_a.product(described_class::QUALITIES)
    end

    it "lists each chord's pitch classes from its root" do
      expect(described_class.chords.first(7).map(&:pitch_class_numbers)).to eq [
        [0, 4, 7], [0, 3, 7], [0, 3, 6], [0, 4, 7, 10], [0, 3, 7, 10], [0, 3, 6, 10], [0, 3, 6, 9]
      ]
    end

    it "is frozen, with its chords" do
      expect([described_class.chords, *described_class.chords, described_class.chords.last.pitch_class_numbers]).to all be_frozen
    end
  end

  describe ".seventh_chords" do
    it "holds the four seventh chords on every root" do
      expect(described_class.seventh_chords.map(&:quality).tally.values).to eq [12, 12, 12, 12]
    end

    it "tells a seventh chord from a triad" do
      expect(described_class.chords.partition(&:seventh?).map(&:length)).to eq [48, 36]
      expect(described_class.chords.count(&:triad?)).to eq 36
    end
  end

  describe ".chord" do
    it "finds the chord on a root number and a quality" do
      expect(described_class.chord(7, :major_minor_seventh_chord).pitch_class_numbers).to eq [7, 11, 2, 5]
    end

    it "is the chord at the root's seven, in the order of the qualities" do
      expect(described_class.chord(11, :diminished_triad)).to equal described_class.chords[11 * 7 + 2]
    end

    it "knows which pitch classes its chord holds" do
      chord = described_class.chord(2, "minor_triad")
      expect([chord.include?(5), chord.include?(6)]).to eq [true, false]
    end

    it "refuses a quality outside the vocabulary" do
      expect { described_class.chord(0, :augmented_triad) }.to raise_error ArgumentError, /unknown quality :augmented_triad/
    end
  end

  {
    "a major triad" => "C4 E4 G4",
    "a minor triad" => "C4 Eb4 G4",
    "a diminished triad" => "C4 Eb4 Gb4",
    "a dominant seventh chord" => "C4 E4 G4 Bb4",
    "a minor seventh chord" => "C4 Eb4 G4 Bb4",
    "a half-diminished seventh chord" => "C4 Eb4 Gb4 Bb4",
    "a diminished seventh chord" => "C4 Eb4 Gb4 Bbb4",
    "a chord in another transposition" => "F#3 A3 C#4 E4",
    "a chord on the last of the twelve roots" => "B3 D#4 F#4 A4",
    "an inverted chord" => "B3 D4 G4",
    "a chord spread over several octaves" => "G2 F4 B5",
    "a dominant seventh chord without its fifth" => "C4 E4 Bb4",
    "a dominant seventh chord without its third" => "C4 G4 Bb4",
    "a minor seventh chord without its fifth" => "C4 Eb4 Bb4",
    "a half-diminished seventh chord without its third" => "C4 Gb4 Bb4",
    "a diminished seventh chord without its third" => "C4 Gb4 Bbb4",
    "a doubled pitch class" => "C4 E4 C5",
    "a single interval of a chord" => "C4 F#4"
  }.each do |description, pitches|
    it "finds #{description} in #{pitches}" do
      expect(chord?(pitches)).to be true
    end
  end

  {
    "a major seventh chord" => "C4 E4 G4 B4",
    "a major seventh chord without its fifth" => "C4 E4 B4",
    "a minor-major seventh chord" => "C4 Eb4 G4 B4",
    "an augmented triad" => "C4 E4 G#4",
    "stacked fourths" => "C4 F4 Bb4",
    "stacked fifths" => "C4 G4 D5",
    "a dominant ninth chord" => "G3 B3 D4 F4 A4",
    "a dominant ninth chord without its third and fifth" => "G3 F4 A4",
    "a semitone" => "B3 C4"
  }.each do |description, pitches|
    it "finds no chord of the vocabulary in #{description}, #{pitches}" do
      expect(chord?(pitches)).to be false
    end
  end
end
