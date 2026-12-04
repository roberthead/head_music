require "spec_helper"

# Page references are to Kent Kennan, Counterpoint: Based on Eighteenth-Century
# Practice, 3rd ed.
describe HeadMusic::Style::Guidelines::AvoidConsecutiveLargeLeaps do
  let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\n#{line}\n") }
  let(:marks) { assess(described_class, flow.voices.first).marks }
  let(:marked_positions) { marks.map { |mark| mark.start_position.to_s } }

  it "says what to do instead" do
    expect(violation_text(described_class)).to eq(
      "Do not follow a large leap with another in the same direction: two leaps of a sixth or more one way " \
      "carry the line too far too suddenly. Turn back, or go on by step."
    )
  end

  describe "two large leaps in the same direction (p. 14)" do
    context "with two sixths upward (Example 21a)" do
      let(:line) { "G C A f|e4|]" }

      it "marks the three notes" do
        expect(marks.map { |mark| mark.voice_events.map { |note| note.pitch.to_s } }).to eq [%w[C4 A4 F5]]
      end
    end

    context "with a sixth and a seventh downward (Example 21b)" do
      let(:line) { "d F G, A,|B,4|]" }

      it "marks it" do
        expect(marked_positions).to eq ["1:1:000"]
      end
    end

    context "with an octave and a seventh upward (Example 21c)" do
      let(:line) { "G, G f e|d4|]" }

      it "marks it" do
        expect(marked_positions).to eq ["1:1:000"]
      end
    end

    context "with three such leaps in a row" do
      let(:line) { "C, A, F d|c4|]" }

      it "marks each pair of them" do
        expect(marked_positions).to eq %w[1:1:000 1:2:000]
      end
    end
  end

  describe "the direction" do
    context "when the line turns back by step after the leap (Example 21d)" do
      let(:line) { "C A G2|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "when the second large leap turns back" do
      let(:line) { "C A C2|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "when a large leap down answers a large leap up" do
      let(:line) { "E c D B,|C4|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end
  end

  describe "the size" do
    context "when the first leap is a fifth" do
      let(:line) { "C G e d|c4|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "when the second leap is a fifth" do
      let(:line) { "C A e d|c4|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end
  end

  describe "what lies between the leaps" do
    context "with a repeated note" do
      let(:line) { "C A A f|e4|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "with a rest inside the first leap" do
      let(:line) { "C z A f|e4|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "with a rest inside the second leap" do
      let(:line) { "C A z f|e4|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "with a tie on the middle note" do
      let(:line) { "C A- A f|e4|]" }

      it "reads the tied note as one, and marks the leaps" do
        expect(marked_positions).to eq ["1:1:000"]
      end
    end
  end
end
