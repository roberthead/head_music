require "spec_helper"

# Page and example numbers are Kennan's, Counterpoint: Based on
# Eighteenth-Century Practice, 3rd ed.
describe HeadMusic::Style::Guidelines::AvoidDirectPerfectConsonances do
  let(:meter) { "4/4" }
  let(:unit) { "1/4" }
  let(:parts) { {upper: upper, lower: lower} }
  let(:flow) do
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:#{meter}
      L:#{unit}
      K:C
      #{parts.map { |name, line| "V:#{name}\n#{line}" }.join("\n")}
    ABC
  end
  let(:marked_positions) do
    flow.voices.map { |voice| assess(described_class, voice).marks.map { |mark| mark.start_position.to_s } }
  end

  shared_examples "no marks in either voice" do
    it "marks neither voice" do
      expect(marked_positions).to eq [[], []]
    end
  end

  shared_examples "one mark in each voice" do |start = "1:1:000"|
    it "marks the approach in both voices" do
      expect(marked_positions).to eq [[start], [start]]
    end
  end

  it "is a weak rule" do
    expect(described_class.strength).to eq :weak
  end

  context "with a voice alone" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nG4|c4|]\n") }

    it "marks nothing" do
      expect(marked_positions).to eq [[]]
    end
  end

  describe "Example 4 (p. 20)" do
    context "with the direct unison of 4a" do
      let(:upper) { "c4|G4|]" }
      let(:lower) { "A4|G4|]" }

      it_behaves_like "one mark in each voice"

      it "marks the notes left and the notes reached" do
        expect(assess(described_class, flow.voices.first).first_mark_code).to eq "1:1:000 to 3:1:000"
      end
    end

    context "with the direct fifth of 4b" do
      let(:upper) { "A4|d4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with the direct octave of 4c, the upper voice leaping over a step" do
      let(:upper) { "G4|c4|]" }
      let(:lower) { "B,4|C4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with the good octave of 4d, the upper voice stepping over a leap of a fourth" do
      let(:upper) { "B4|c4|]" }
      let(:lower) { "G,4|C4|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "the interval reached" do
    context "with similar motion into a twelfth" do
      let(:upper) { "a4|d'4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with similar motion into a fifteenth" do
      let(:upper) { "G4|c4|]" }
      let(:lower) { "B,,4|C,4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with similar motion into a sixth" do
      let(:upper) { "A4|e4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with similar motion into a perfect fourth" do
      let(:upper) { "A4|c4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with similar motion into a diminished fifth" do
      let(:upper) { "e4|f4|]" }
      let(:lower) { "G,4|B,4|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "the motion" do
    context "with contrary motion into a fifth" do
      let(:upper) { "e4|d4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with one voice repeating its pitch" do
      let(:upper) { "d4|d4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with one voice tied into the fifth" do
      let(:upper) { "d4-|d4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with one voice holding the note it leapt to while the other moves on" do
      let(:upper) { "A2 d2-|d4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with both voices repeating a fifth" do
      let(:upper) { "d4|d4|]" }
      let(:lower) { "G4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a tied note left for the fifth" do
      let(:upper) { "A2-A2|d4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with parallel fifths, which another rule marks" do
      let(:upper) { "c4|d4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a fifth moving to a twelfth, parallel but for the octave" do
      let(:upper) { "c4|d'4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a fifth moving similarly to an octave" do
      let(:upper) { "c4|g4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with a diminished fifth moving to a perfect one (Example 3c)" do
      let(:upper) { "f4|g4|]" }
      let(:lower) { "B,4|C4|]" }

      it_behaves_like "one mark in each voice"
    end
  end

  describe "the sonority left" do
    context "when the last attack before the fifth makes the motion contrary" do
      let(:upper) { "A2 e2|d4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "when the last attack before the fifth makes the motion similar" do
      let(:upper) { "e2 A2|d4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with a rest in the upper voice before the fifth" do
      let(:upper) { "A2 z2|d4|]" }
      let(:lower) { "F4|G4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a rest in the lower voice before the fifth" do
      let(:upper) { "A4|d4|]" }
      let(:lower) { "F2 z2|G4|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "the beat reached" do
    context "with the fifth on the third beat of four" do
      let(:upper) { "A2 d2|]" }
      let(:lower) { "F2 G2|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with the fifth on the second beat of four" do
      let(:upper) { "A d3|]" }
      let(:lower) { "F G3|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with the fifth on the fourth beat of four" do
      let(:upper) { "A3 d|]" }
      let(:lower) { "F3 G|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with three eighths to the bar" do
      let(:meter) { "3/8" }
      let(:unit) { "1/8" }

      context "with the fifth on the downbeat" do
        let(:upper) { "A3|d3|]" }
        let(:lower) { "F3|G3|]" }

        it_behaves_like "one mark in each voice"
      end

      context "with the fifth on the second eighth" do
        let(:upper) { "A d2|]" }
        let(:lower) { "F G2|]" }

        it_behaves_like "no marks in either voice"
      end

      context "with the fifth on the third eighth" do
        let(:upper) { "A2 d|]" }
        let(:lower) { "F2 G|]" }

        it_behaves_like "no marks in either voice"
      end
    end

    context "with nine eighths to the bar" do
      let(:meter) { "9/8" }
      let(:unit) { "1/8" }

      context "with the fifth on the second beat" do
        let(:upper) { "A3 d6|]" }
        let(:lower) { "F3 G6|]" }

        it_behaves_like "one mark in each voice"
      end

      context "with the fifth on the third beat" do
        let(:upper) { "A6 d3|]" }
        let(:lower) { "F6 G3|]" }

        it_behaves_like "one mark in each voice"
      end

      context "with the fifth on the second eighth" do
        let(:upper) { "A d2 z6|]" }
        let(:lower) { "F G2 z6|]" }

        it_behaves_like "no marks in either voice"
      end

      context "with the fifth on the sixth eighth" do
        let(:upper) { "z3 A2 d z3|]" }
        let(:lower) { "z3 F2 G z3|]" }

        it_behaves_like "no marks in either voice"
      end
    end
  end

  describe "the cadence excepted" do
    context "with the upper voice stepping down over a leap down a fifth" do
      let(:upper) { "d4|c4|]" }
      let(:lower) { "G4|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with the same shape closing on a unison" do
      let(:upper) { "B,4|C4|]" }
      let(:lower) { "G,4|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with the same shape reaching a fifth, not the octave Kennan names" do
      let(:upper) { "f4|g4|]" }
      let(:lower) { "G,4|C4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with the upper voice skipping a third over the leap of a fourth" do
      let(:upper) { "A4|c4|]" }
      let(:lower) { "G,4|C4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with the lower voice skipping only a third" do
      let(:upper) { "B4|c4|]" }
      let(:lower) { "A,4|C4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with the lower voice leaping a sixth" do
      let(:upper) { "B4|c4|]" }
      let(:lower) { "E,4|C4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with the lower voice leaping an augmented fourth" do
      let(:upper) { "a4|b4|]" }
      let(:lower) { "F,4|B,4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with the upper voice moving an augmented second" do
      let(:upper) { "_a4|b4|]" }
      let(:lower) { "^F,4|B,4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with the lower voice leaping an eleventh" do
      let(:upper) { "B4|c4|]" }
      let(:lower) { "G,,4|C4|]" }

      it_behaves_like "one mark in each voice"
    end

    context "with the lower voice written first" do
      let(:parts) { {lower: "G,4|C4|]", upper: "B4|c4|]"} }

      it_behaves_like "no marks in either voice"
    end

    context "with the step below and the leap of a fourth above, written lower voice first" do
      let(:parts) { {lower: "B,4|C4|]", upper: "G4|c4|]"} }

      it_behaves_like "one mark in each voice"
    end
  end
end
