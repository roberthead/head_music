require "spec_helper"

describe HeadMusic::Style::Guideline::ChordOutline do
  def chord?(pitches)
    described_class.new(pitches.split.map { |pitch| HeadMusic::Rudiment::Pitch.get(pitch) }).chord?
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
