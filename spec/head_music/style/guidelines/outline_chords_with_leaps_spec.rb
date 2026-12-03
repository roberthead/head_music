require "spec_helper"

# "When two or more leaps are made in the same direction, the ear interprets
# all the notes as belonging to the same harmony, assuming that none of them
# is clearly nonharmonic. Therefore, consecutive leaps should involve only
# notes that form a harmony acceptable in the style being used" (Kent Kennan,
# Counterpoint: Based on Eighteenth-Century Practice, 3rd ed., p. 13).
describe HeadMusic::Style::Guidelines::OutlineChordsWithLeaps do
  def voices_of(*lines)
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\n" + lines.each_with_index.map { |line, index| "V:v#{index}\n#{line}\n" }.join).voices
  end

  def found_in(line)
    assess(described_class, voices_of(line).first)
  end

  def spans(assessment)
    assessment.marks.map(&:to_s)
  end

  # A rest follows the third note of each, so nothing resolves it and nothing
  # else in the line is read.
  context "with the successions Kennan rules out in Example 20" do
    {
      "two fourths" => "C F _B",
      "a third and a seventh" => "C E d",
      "a fourth and a seventh" => "C F e",
      "two fifths" => "C G d"
    }.each do |description, notes|
      it "marks #{description}, #{notes}" do
        expect(spans(found_in("#{notes} z|]"))).to eq ["1:1:000 to 1:4:000"]
      end
    end
  end

  context "with other leaps that belong to no chord of the style" do
    {
      "a major seventh chord" => "C E B",
      "a major seventh chord without its third" => "C G B",
      "an augmented triad" => "C E ^G",
      "two descending fifths" => "d G C",
      "two descending fourths" => "_B F C"
    }.each do |description, notes|
      it "marks #{description}, #{notes}" do
        expect(spans(found_in("#{notes} z|]"))).to eq ["1:1:000 to 1:4:000"]
      end
    end
  end

  context "with leaps that outline a chord of the style" do
    {
      "a major triad" => "C E G",
      "a minor triad" => "C _E G",
      "a diminished triad" => "C _E _G",
      "a triad in first inversion" => "E G c",
      "a triad in second inversion" => "G, C E",
      "a descending triad" => "g e c",
      "an octave and a third" => "C c e",
      "a dominant seventh chord without its fifth" => "C E _B",
      "a dominant seventh chord without its third" => "C G _B",
      "a minor seventh chord without its fifth" => "C _E _B",
      "a half-diminished seventh chord without its third" => "C _G _B",
      "a diminished seventh chord without its third" => "B, F _A"
    }.each do |description, notes|
      it "accepts #{description}, #{notes}" do
        expect(found_in("#{notes} z|]")).to be_adherent
      end
    end
  end

  context "when the third note then moves by step" do
    it "accepts a step down" do
      expect(found_in("C F _B A|G4|]")).to be_adherent
    end

    it "accepts a step up" do
      expect(found_in("C F _B c|G4|]")).to be_adherent
    end
  end

  context "when the third note does not move by step" do
    it "marks the leaps where it leaps away" do
      expect(spans(found_in("C F _B F|F4|]"))).to eq ["1:1:000 to 1:4:000"]
    end

    it "marks the leaps where it is repeated" do
      expect(spans(found_in("C F _B _B|A4|]"))).to eq ["1:1:000 to 1:4:000"]
    end

    it "marks the leaps where the line ends on it" do
      expect(spans(found_in("E C F _B|]"))).to eq ["1:2:000 to 2:1:000"]
    end
  end

  context "when the second leap turns back" do
    it "accepts the notes of Example 20 with the second interval reversed" do
      expect(["C F _B, z|]", "C E F, z|]", "C F G, z|]", "C G D z|]"].map { |line| found_in(line) }).to all be_adherent
    end
  end

  context "when one of the two intervals is not a leap" do
    it "accepts a step and a leap" do
      expect(found_in("C D _B z|]")).to be_adherent
    end

    it "accepts a leap and a step" do
      expect(found_in("C B c z|]")).to be_adherent
    end

    it "accepts a repeated note and a leap" do
      expect(found_in("C C B z|]")).to be_adherent
    end
  end

  context "with a rest" do
    it "reads no leap across a rest between the notes" do
      expect(found_in("C F z _B|z4|]")).to be_adherent
    end

    it "takes no step across a rest for a resolution" do
      expect(spans(found_in("C F _B z|A4|]"))).to eq ["1:1:000 to 1:4:000"]
    end
  end

  context "with a tied note" do
    it "reads the tied third note as one note, resolved by the step that follows it" do
      expect(found_in("C F _B2-|_B A G2|]")).to be_adherent
    end

    it "marks through to the end of a tied third note" do
      expect(spans(found_in("C F _B2-|_B F G2|]"))).to eq ["1:1:000 to 2:2:000"]
    end

    it "reads a tied middle note as one note" do
      expect(spans(found_in("z2 C F-|F _B z2|]"))).to eq ["1:3:000 to 2:3:000"]
    end
  end

  # Each overlapping pair of leaps is judged on its own.
  context "with three leaps in one direction" do
    it "marks the pair that outlines no chord and leaves the pair that does" do
      expect(spans(found_in("C E G c|f z3|]"))).to eq ["1:3:000 to 2:2:000"]
    end

    it "marks both pairs where neither outlines a chord" do
      expect(spans(found_in("C F _B _e|z4|]"))).to eq ["1:1:000 to 1:4:000", "1:2:000 to 2:1:000"]
    end

    it "accepts four notes of a major seventh chord, since each three of them make a triad" do
      expect(found_in("C E G B|z4|]")).to be_adherent
    end

    it "takes no leap for a resolution" do
      expect(spans(found_in("C F _B d|z4|]"))).to eq ["1:1:000 to 1:4:000"]
    end
  end

  context "with one fault" do
    let(:found) { found_in("C F _B z|]") }

    it "costs one penalty factor" do
      expect(found.fitness).to eq HeadMusic::PENALTY_FACTOR
    end

    it "says how to mend it" do
      expect(found.message).to eq "Keep two leaps in the same direction inside one chord, or resolve the last note by step."
    end
  end

  context "with the fault in the other voice" do
    let(:voices) { voices_of("C F _B z|]", "C,4|]") }

    it "marks the voice that carries it" do
      expect(assess(described_class, voices.first)).not_to be_adherent
    end

    it "leaves the other voice alone" do
      expect(assess(described_class, voices.last)).to be_adherent
    end
  end

  it "has nothing to mark in an empty voice" do
    voice = HeadMusic::Content::Voice.new
    expect(assess(described_class, voice)).to be_adherent
  end
end
