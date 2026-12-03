require "spec_helper"

# Page references are to Kent Kennan, Counterpoint: Based on Eighteenth-Century
# Practice, 3rd ed.
describe HeadMusic::Style::Guidelines::AvoidAugmentedSeconds do
  let(:key) { "Cm" }
  let(:unit) { "1/4" }
  let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:#{unit}\nK:#{key}\n#{line}\n") }
  let(:marked_positions) do
    assess(described_class, flow.voices.first).marks.map { |mark| mark.start_position.to_s }
  end

  it "says what to do instead" do
    expect(violation_text(described_class)).to eq(
      "Avoid the augmented second: move between these two notes another way, " \
      "unless the notes around them outline a diminished seventh chord."
    )
  end

  describe "the interval (p. 12)" do
    context "when the line rises from the sixth degree to the raised seventh" do
      let(:line) { "G A =B c|]" }

      it "marks the two notes" do
        marks = assess(described_class, flow.voices.first).marks

        expect(marks.map { |mark| mark.voice_events.map { |note| note.pitch.to_s } }).to eq [%w[A♭4 B4]]
      end
    end

    context "when the line falls from the raised seventh to the sixth degree" do
      let(:line) { "c =B A G|]" }

      it "marks it" do
        expect(marked_positions).to eq ["1:2:000"]
      end
    end

    context "when the same two keys are spelled as a minor third" do
      let(:line) { "G ^G =B c|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "when the sixth degree is raised as well" do
      let(:line) { "G =A =B c|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "when the two notes lie a ninth apart" do
      let(:line) { "G A, =B c|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end
  end

  describe "the diminished seventh outline (p. 12)" do
    context "with Example 18, from Invention No. 13" do
      let(:key) { "Am" }
      let(:unit) { "1/16" }
      let(:line) { "^GBeB ^GBDF ^GFDF B,FED|CEAE CEA,C ^DCA,C ^F,CB,A,|]" }

      it "marks none of its four augmented seconds" do
        expect(marked_positions).to eq []
      end
    end

    context "when the augmented second closes a broken diminished seventh chord" do
      let(:line) { "D F A =B|c4|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "when it opens one" do
      let(:line) { "g A =B d|f4|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "when it lies in the middle of one" do
      let(:line) { "g F A =B|d c3|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "when every four notes around it hold a note from outside the chord" do
      let(:line) { "e F A =B|c4|]" }

      it "marks it" do
        expect(marked_positions).to eq ["1:3:000"]
      end
    end

    context "when the notes around it hold only two tones of the chord" do
      let(:line) { "A =B A =B|]" }

      it "marks each augmented second" do
        expect(marked_positions).to eq %w[1:1:000 1:2:000 1:3:000]
      end
    end

    context "when a phrase of three notes is itself the broken chord" do
      let(:line) { "F A =B z|c4|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end
  end

  describe "a rest" do
    context "when it falls between the two notes" do
      let(:line) { "G A z =B|c4|]" }

      it "marks nothing" do
        expect(marked_positions).to eq []
      end
    end

    context "when it cuts the augmented second off from the rest of the chord" do
      let(:line) { "D F z2|A =B c2|]" }

      it "marks it" do
        expect(marked_positions).to eq ["2:1:000"]
      end
    end
  end

  describe "a tied note" do
    context "when the tied note is the first of the two" do
      let(:line) { "G2 A2-|A =B c2|]" }

      it "marks the augmented second from where the note began" do
        expect(marked_positions).to eq ["1:3:000"]
      end
    end

    context "when the tie would otherwise fill out the four notes" do
      let(:line) { "e F- F A|=B c3|]" }

      it "counts the tied note once, and marks the augmented second" do
        expect(marked_positions).to eq ["1:4:000"]
      end
    end
  end
end
