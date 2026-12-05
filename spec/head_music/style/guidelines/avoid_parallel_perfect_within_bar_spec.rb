require "spec_helper"

# Page and example numbers are Kennan's, Counterpoint: Based on
# Eighteenth-Century Practice, 3rd ed.
describe HeadMusic::Style::Guidelines::AvoidParallelPerfectWithinBar do
  def flow_of(upper, lower, meter: "4/4", unit: "1/4")
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:#{meter}
      L:#{unit}
      K:C
      V:upper
      #{upper}
      V:lower
      #{lower}
    ABC
  end

  def marks_in(upper, lower, guideline: described_class, **)
    flow_of(upper, lower, **).voices.map { |voice| assess(guideline, voice).marks.map(&:code) }
  end

  def marks_for(upper, lower, **)
    marks_in(upper, lower, **).first
  end

  it "marks a pair once in each voice" do
    expect(marks_in("c d e2|]", "C D C2|]")).to eq [["1:1:000 to 1:3:000"], ["1:1:000 to 1:3:000"]]
  end

  it "marks an arrival once, though the fifth before it was struck and then held" do
    expect(marks_in("g2- g a|c'4|]", "C2 C D|c4|]")).to eq [["1:1:000 to 2:1:000"], ["1:1:000 to 2:1:000"]]
  end

  it "has nothing to mark in a voice alone" do
    flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nc d e2|]\n")

    expect(assess(described_class, flow.voices.first).marks).to be_empty
  end

  describe "a diminished fifth to a perfect fifth (p. 20, Example 3c)" do
    it "marks the succession at successive attacks" do
      expect(marks_for("e f g2|]", "C B, C2|]")).to eq ["1:2:000 to 2:1:000"]
    end

    it "marks it across the barline, where both attacks are downbeats" do
      expect(marks_for("f4|g4|]", "B,4|C4|]")).to eq ["1:1:000 to 3:1:000"]
    end

    it "leaves a perfect fifth that moves to a diminished fifth" do
      expect(marks_for("e g f e|]", "C C B, C|]")).to be_empty
    end

    it "leaves the succession with a note between, which may resolve the dissonance" do
      expect(marks_for("e f e g|]", "C B,2 C|]")).to be_empty
    end

    it "leaves a perfect twelfth reached in contrary motion" do
      expect(marks_for("e f g2|]", "C B, C,2|]")).to be_empty
    end

    it "leaves a diminished fifth that moves to a sixth in similar motion" do
      expect(marks_for("f a g2|]", "B, C E2|]")).to be_empty
    end

    it "leaves a diminished fourth that moves to an octave in similar motion" do
      expect(marks_for("c e g2|]", "^G, E C2|]")).to be_empty
    end

    it "leaves an augmented fourth that moves to a perfect fifth" do
      expect(marks_for("e B c2|]", "C F F2|]")).to be_empty
    end
  end

  describe "the same interval at successive attacks (pp. 19-20, 47)" do
    it "marks parallel octaves, note against note" do
      expect(marks_for("c d e2|]", "C D C2|]")).to eq ["1:1:000 to 1:3:000"]
    end

    it "marks parallel fifths, as in Example 3a" do
      expect(marks_for("G A c2|]", "C D E2|]")).to eq ["1:1:000 to 1:3:000"]
    end

    it "marks parallel unisons" do
      expect(marks_for("E D E2|]", "E D C2|]")).to eq ["1:1:000 to 1:3:000"]
    end

    it "marks the octaves formed by an added note against a held one, as in Example 18" do
      expect(marks_for("B c|]", "G,/2 B,/2 C|]", meter: "2/4")).to eq ["1:1:000 to 2:1:000"]
    end

    it "marks the octave at the fourth note of four and the next beat, as in Example 9c" do
      expect(marks_for("EDEC G4|]", "C,4 G,4|]", meter: "2/4", unit: "1/16")).to eq ["1:1:000 to 2:1:000"]
    end

    it "accepts a fifth followed by an octave" do
      expect(marks_for("G d e2|]", "C D C2|]")).to be_empty
    end

    it "accepts a twelfth answered by a fifth in contrary motion" do
      expect(marks_for("g B c2|]", "C E E2|]")).to be_empty
    end

    it "accepts an octave leap against a held note" do
      expect(marks_for("c c' e2|]", "C2 C2|]")).to be_empty
    end

    it "accepts an octave leap against a note struck again" do
      expect(marks_for("c c' e2|]", "C C C2|]")).to be_empty
    end

    it "accepts an octave struck again in both voices" do
      expect(marks_for("c c e2|]", "C C C2|]")).to be_empty
    end

    it "marks octaves on either side of a rest in both voices" do
      expect(marks_for("c z d2|]", "C z D2|]")).to eq ["1:1:000 to 2:1:000"]
    end

    it "finds no interval where one voice rests" do
      expect(marks_for("z d e2|]", "C D C2|]")).to be_empty
    end

    it "leaves a pair of downbeats to NoParallelPerfectOnDownbeats" do
      marks = [described_class, HeadMusic::Style::Guidelines::NoParallelPerfectOnDownbeats].map do |guideline|
        marks_for("c4|d4|e4|]", "C4|D4|C4|]", guideline: guideline)
      end

      expect(marks).to eq [[], ["1:1:000 to 3:1:000"]]
    end
  end

  describe "the same interval struck by both voices with notes between (pp. 46-47, Example 17)" do
    {
      "the open octaves of a" => ["c d e2|]", "C2 E2|]"],
      "the symmetrical octaves on strong beats of b" => ["c e d f|]", "C2 D2|]"],
      "the open fifths of e" => ["G2 B2|]", "C D E2|]"],
      "the symmetrical fifths on strong beats of f" => ["G E A F|]", "C2 D2|]"]
    }.each do |name, (upper, lower)|
      it "marks #{name}" do
        expect(marks_for(upper, lower, meter: "2/2")).to eq ["1:1:000 to 2:1:000"]
      end
    end

    {
      "the symmetrical octaves on weak beats of c" => ["c e d f|]", "E2 F2|]"],
      "the asymmetrical octaves of d" => ["e c d f|]", "E2 F2|]"],
      "the symmetrical fifths on weak beats of g" => ["E G F A|]", "C2 D2|]"],
      "the asymmetrical fifths of h" => ["G E F A|]", "C2 D2|]"]
    }.each do |name, (upper, lower)|
      it "accepts #{name}" do
        expect(marks_for(upper, lower, meter: "2/2")).to be_empty
      end
    end

    it "marks the octaves of b two beats apart in 4/4, with their single note between" do
      expect(marks_for("c e d f|]", "C2 D2|]")).to eq ["1:1:000 to 2:1:000"]
    end

    it "marks octaves on successive beats with three notes between, as in Example 9a" do
      expect(marks_for("CDEF G4|]", "C,4 G,4|]", meter: "2/4", unit: "1/16")).to eq ["1:1:000 to 2:1:000"]
    end

    it "accepts them two beats apart with three notes between" do
      expect(marks_for("C D E F G4|]", "C,4 G,4|]", unit: "1/8")).to be_empty
    end

    it "accepts them a beat before the barline and on the downbeat, with two notes between" do
      expect(marks_for("z c d e|f4|]", "z C3|F4|]")).to be_empty
    end

    it "accepts fifths on successive beats where both voices strike another interval between" do
      expect(marks_for("g e a f e2 d2|c8|]", "C G, D A, C2 B,2|C8|]", unit: "1/8")).to be_empty
    end

    it "marks them a dotted quarter apart in 9/8, where that is the beat" do
      expect(marks_for("C D E F3 z3|]", "C,3 F,3 z3|]", meter: "9/8", unit: "1/8")).to eq ["1:1:000 to 1:7:000"]
    end

    it "accepts them a dotted quarter apart in 3/4, where it is a beat and a half" do
      expect(marks_for("C D E F3|]", "C,3 F,3|]", unit: "1/8", meter: "3/4")).to be_empty
    end

    it "marks them an eighth apart in 3/8" do
      expect(marks_for("cd e2 z2|]", "C2 E2 z2|]", meter: "3/8", unit: "1/16")).to eq ["1:1:000 to 1:3:000"]
    end
  end

  # "One special case should be mentioned. The consecutive 5ths illustrated in
  # the next example are not considered objectionable, since the second of the
  # two is unessential. They may therefore be used freely" (p. 47).
  describe "fifths whose second is unessential (p. 47, Example 19)" do
    # His third bar is the fourth here, after a pickup: C sharp over F sharp,
    # then B over E. The reader cannot choose between V7 and the tonic
    # six-four there, and B is no part of the one, nor E of the other.
    it "accepts the fifths of Scarlatti's Sonata K. 377" do
      marks = KennanExamples::SCARLATTI_K377.flow.voices.map { |voice| assess(described_class, voice).marks.map(&:code) }

      expect(marks).to eq [[], []]
    end

    it "accepts a fifth on a passing tone of a chord the reader names" do
      expect(marks_for("e g f/4 d/4 c/4 B/4 c|]", "C E G,/2 F,/2 E,|]")).to be_empty
    end

    # "It then resolves to a harmony note or becomes harmonic itself as the
    # other voice moves" (p. 30).
    it "marks the fifth where the note foreign to the chord is left by leap" do
      expect(marks_for("e g f/4 d/4 c/4 A/4 c|]", "C E G,/2 F,/2 E,|]")).to eq ["1:3:000 to 1:4:000"]
    end

    it "keeps the mark of a second fifth on a strong beat, though one of its notes is foreign" do
      flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:Dm\nV:upper\nf c' =b a|a4|]\nV:lower\nD F E ^C|D4|]\n")

      expect(assess(described_class, flow.voices.first).marks.map(&:code)).to eq ["1:2:000 to 1:4:000"]
    end

    it "reads the harmony of the two voices it judges, whatever a third adds" do
      flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:upper\ne g f/4 d/4 c/4 B/4 c|]\nV:lower\nC E G,/2 F,/2 E,|]\nV:third\nz2 A z|]\n")

      expect(assess(described_class, flow.voices.first).marks).to be_empty
    end

    it "marks fifths whose second is the root and fifth of its chord" do
      expect(marks_for("e g g/2 d/2 c2|]", "C E B,/2 G,/2 F,2|]")).to eq ["1:3:480 to 2:2:000"]
    end

    it "marks fifths whose second is the root and fifth of one of two chords the reader cannot choose between" do
      expect(marks_for("e' d'/2 c'/2 c'2|]", "A G,/2 E/2 C2|]")).to eq ["1:1:000 to 1:2:480"]
    end

    it "marks octaves whose second is unessential" do
      expect(marks_for("e2 e/2 d/2 c2|]", "C2 E/2 D/2 C2|]")).to include "1:3:000 to 1:4:000"
    end

    it "marks a diminished fifth that moves to an unessential perfect fifth" do
      expect(marks_for("d2 f/2 g/2 f|e4|]", "G,2 B,/2 C/2 D|C4|]")).to eq ["1:3:000 to 1:4:000"]
    end
  end

  describe "the same interval off the beat and on the next beat, one attack between (p. 64, Example 9)" do
    it "marks the octave at the third note of four, as in b" do
      expect(marks_for("EDCE G4|]", "C,4 G,4|]", meter: "2/4", unit: "1/16")).to eq ["1:1:000 to 2:1:000"]
    end

    it "accepts the octave at the second note of four, the least objectionable, as in d" do
      expect(marks_for("ECEF G4|]", "C,4 G,4|]", meter: "2/4", unit: "1/16")).to be_empty
    end

    it "accepts an octave that one voice strikes under a held note a whole beat before the next" do
      expect(marks_for("c2 d2|]", "G, C/ E/ D2|]")).to be_empty
    end

    it "accepts an octave on one beat and another two beats on, a note between" do
      expect(marks_for("E C E G|]", "C,3 G,|]")).to be_empty
    end

    it "accepts an octave at the second note of four and another struck at the fourth, off the beat" do
      expect(marks_for("ECDF G4|]", "C,3F, E,4|]", meter: "2/4", unit: "1/16")).to be_empty
    end

    it "marks the octave at the third thirty-second of an eighth in 3/8" do
      expect(marks_for("EDCE G4 z4|]", "C,4 G,4 z4|]", meter: "3/8", unit: "1/32")).to eq ["1:1:000 to 1:3:000"]
    end

    it "marks the octave an eighth after the dotted-quarter beat of 9/8" do
      expect(marks_for("E C E G3 z3|]", "C,3 G,3 z3|]", meter: "9/8", unit: "1/8")).to eq ["1:1:000 to 1:7:000"]
    end

    it "accepts an octave on the beat that one voice has tied into" do
      expect(marks_for("z2 e2 f4 z8|]", "E3 F-F4 z8|]", unit: "1/16")).to be_empty
    end

    it "marks that octave where the voice strikes it again" do
      expect(marks_for("z2 e2 f4 z8|]", "E3 F F4 z8|]", unit: "1/16")).to eq ["1:1:000 to 1:3:000"]
    end
  end
end
