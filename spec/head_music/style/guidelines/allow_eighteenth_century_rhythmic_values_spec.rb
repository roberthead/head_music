require "spec_helper"

describe HeadMusic::Style::Guidelines::AllowEighteenthCenturyRhythmicValues do
  let(:meter) { "4/4" }
  let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:#{meter}\nL:1/8\nK:C\n#{line}\n") }
  let(:marked_positions) { assess(described_class, flow.voices.first).marks.map { |mark| mark.start_position.to_s } }

  describe "note values" do
    context "with every value from the whole note to the thirty-second" do
      let(:line) { "c8|d4 e2 f g/ a/4 b/4|c'8|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a dotted eighth and a dotted half" do
      let(:line) { "c3/ d/ e6|c8|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a sixty-fourth note" do
      let(:line) { "c4 d2 e3/ f/8 g/8 a/4|c8|]" }

      it "marks each" do
        expect(marked_positions).to eq ["1:4:720", "1:4:780"]
      end
    end

    context "with a breve" do
      let(:meter) { "4/2" }
      let(:line) { "c16|d8 e8|]" }

      it { expect(marked_positions).to eq ["1:1:000"] }
    end

    context "with a double-dotted quarter" do
      let(:line) { "c7/ d/ e4|c8|]" }

      it { expect(marked_positions).to eq ["1:1:000"] }
    end

    context "with a long note tied to a sixty-fourth" do
      let(:line) { "c4- c/8 d7/8 e3|c8|]" }

      it "marks the tied note for the value it holds" do
        expect(marked_positions).to include "1:1:000"
      end
    end
  end

  describe "placement against the meter" do
    context "with a dotted quarter on the beat and the eighth after it" do
      let(:line) { "c3 d e2 f2|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a dotted quarter begun off the beat, ending on a strong beat" do
      let(:line) { "z c3 d2 z2|]" }

      it "marks the dotted quarter" do
        expect(marked_positions).to eq ["1:1:480"]
      end
    end

    context "with the same rhythm written with a tie" do
      let(:line) { "z c- c2 d2 z2|]" }

      it "marks the tied note" do
        expect(marked_positions).to eq ["1:1:480"]
      end
    end

    context "with a tied note begun on the beat" do
      let(:line) { "c2- c d e2 f2|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a plain quarter begun off the beat" do
      let(:line) { "z c2 d e2 z2|]" }

      it "leaves the syncopation alone" do
        expect(marked_positions).to eq []
      end
    end

    context "with a dotted quarter off the beat followed by a longer note" do
      let(:line) { "z c3 d4|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a dotted quarter off the beat followed by one as long" do
      let(:line) { "z c3 d3 z|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a dotted quarter off the beat followed by a rest" do
      let(:line) { "z c3 z2 d2|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a dotted quarter that ends the line" do
      let(:line) { "z c3 z4|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a tie across the bar line from a weak beat to a beat as weak" do
      let(:line) { "c6 d2-|d2 e2 f4|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a dotted quarter on the fourth eighth of 9/8" do
      let(:meter) { "9/8" }
      let(:line) { "c3 d3 e f g|c9|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a tied note on the third eighth of 9/8 that ends on the seventh" do
      let(:meter) { "9/8" }
      let(:line) { "c d e2-e2 f g a|c9|]" }

      it "marks it, the next note falling on a stronger eighth" do
        expect(marked_positions).to eq ["1:3:000"]
      end
    end

    context "with a plain quarter in 9/8 that ends on a stronger eighth than it began on" do
      let(:meter) { "9/8" }
      let(:line) { "c d2 e f g a b c'|c9|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a dotted eighth on the second eighth of 3/8" do
      let(:meter) { "3/8" }
      let(:line) { "c d3/ e/|c3|]" }

      it { expect(marked_positions).to eq [] }
    end

    context "with a dotted quarter on the second quarter of 3/4" do
      let(:meter) { "3/4" }
      let(:line) { "c2 d3 e|c6|]" }

      it { expect(marked_positions).to eq [] }
    end
  end

  it "lowers the grade once for each note and does not end it" do
    flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/8\nK:C\nz c3 d2 z2|z c3 d2 z2|]\n")
    expect(assess(described_class, flow.voices.first).fitness).to be_within(0.001).of(HeadMusic::PENALTY_FACTOR**2)
  end
end
