require "spec_helper"

describe HeadMusic::Style::Guidelines::ConsonantClimax do
  subject { assess(described_class, voice) }

  let(:voice) { HeadMusic::Content::Voice.new }

  context "with no notes" do
    it { is_expected.to be_adherent }
  end

  context "with an ascending melody" do
    context "when the high note occurs once" do
      context "when on the 3rd scale degree" do
        before do
          %w[C D E D C G3 A3 D C].each.with_index(1) do |pitch, bar|
            voice.place("#{bar}:1", :whole, pitch)
          end
        end

        it { is_expected.to be_adherent }
      end

      context "when on the 7th scale degree" do
        before do
          %w[C D E G B G F E D C].each.with_index(1) do |pitch, bar|
            voice.place("#{bar}:1", :whole, pitch)
          end
        end

        its(:fitness) { is_expected.to be < 1 }
      end
    end

    context "when the high note occurs twice" do
      context "when on the 3rd scale degree" do
        context "with one step between" do
          before do
            %w[C D E D E C G3 A3 D C].each.with_index(1) do |pitch, bar|
              voice.place("#{bar}:1", :whole, pitch)
            end
          end

          it { is_expected.to be_adherent }
        end

        context "with one skip between" do
          before do
            %w[C D E C E C G3 A3 B3 C].each.with_index(1) do |pitch, bar|
              voice.place("#{bar}:1", :whole, pitch)
            end
          end

          its(:fitness) { is_expected.to be <= HeadMusic::PENALTY_FACTOR }
        end

        context "with more than one note between" do
          before do
            %w[C D E D C E D G3 A3 D C].each.with_index(1) do |pitch, bar|
              voice.place("#{bar}:1", :whole, pitch)
            end
          end

          its(:fitness) { is_expected.to be <= HeadMusic::PENALTY_FACTOR }
        end
      end

      context "when on the 7th scale degree" do
        before do
          %w[C D E G B A B G E D C].each.with_index(1) do |pitch, bar|
            voice.place("#{bar}:1", :whole, pitch)
          end
        end

        its(:fitness) { is_expected.to be < HeadMusic::PENALTY_FACTOR }
      end
    end

    context "when the high note occurs three times" do
      before do
        %w[C D E D C E D E D G3 A3 D C].each.with_index(1) do |pitch, bar|
          voice.place("#{bar}:1", :whole, pitch)
        end
      end

      its(:fitness) { is_expected.to be < HeadMusic::PENALTY_FACTOR }
    end
  end

  context "with a descending melody" do
    context "when the low note occurs once" do
      context "when on the 3rd scale degree" do
        before do
          %w[C4 B3 G3 A3 F3 E3 G3 B3 C].each.with_index(1) do |pitch, bar|
            voice.place("#{bar}:1", :whole, pitch)
          end
        end

        it { is_expected.to be_adherent }
      end

      context "when on the 2nd scale degree" do
        before do
          %w[C4 B3 G3 D3 E3 G3 B3 C4].each.with_index(1) do |pitch, bar|
            voice.place("#{bar}:1", :whole, pitch)
          end
        end

        its(:fitness) { is_expected.to be < 1 }
      end
    end

    context "when the low note occurs twice" do
      context "when on the 3rd scale degree" do
        context "with one step between" do
          before do
            %w[C4 B3 G3 A3 F3 E3 F3 E3 G3 B3 C].each.with_index(1) do |pitch, bar|
              voice.place("#{bar}:1", :whole, pitch)
            end
          end

          it { is_expected.to be_adherent }
        end

        context "with one skip between" do
          before do
            %w[C4 G3 A3 F3 E3 G3 E3 F3 G3 B3 C4].each.with_index(1) do |pitch, bar|
              voice.place("#{bar}:1", :whole, pitch)
            end
          end

          its(:fitness) { is_expected.to be <= HeadMusic::PENALTY_FACTOR }
        end

        context "with more than one note between" do
          before do
            %w[C4 B3 G3 A3 F3 E3 F3 G3 F3 E3 G3 B3 C].each.with_index(1) do |pitch, bar|
              voice.place("#{bar}:1", :whole, pitch)
            end
          end

          its(:fitness) { is_expected.to be <= HeadMusic::PENALTY_FACTOR }
        end
      end
    end
  end

  context "with an extreme that steps to a final on the tonic" do
    def climax_marks(*pitches)
      pitches.each.with_index(1) { |pitch, bar| voice.place("#{bar}:1", :whole, pitch) }
      assess(described_class, voice).marks.map(&:code)
    end

    it "accepts a line that rises an octave and closes from the second above" do
      expect(climax_marks(*%w[C4 D4 F4 E4 G4 A4 G4 B4 D5 C5])).to be_empty
    end

    it "accepts a line that falls an octave and closes from the leading tone below" do
      expect(climax_marks(*%w[C5 B4 G4 A4 F4 E4 D4 C4 B3 C4])).to be_empty
    end

    it "accepts a line that opens on its top tonic, falls, and closes from the second above" do
      expect(climax_marks(*%w[C5 B4 G4 A4 F4 E4 G4 B4 D5 C5])).to be_empty
    end

    it "marks the same second where the line reached it earlier" do
      expect(climax_marks(*%w[C4 E4 G4 D5 B4 A4 B4 D5 C5])).to eq ["4:1:000 to 5:1:000"]
    end

    it "marks a final the line had already reached, two notes before" do
      expect(climax_marks(*%w[C4 D4 F4 E4 G4 A4 C5 B4 D5 C5])).to eq ["7:1:000 to 8:1:000", "10:1:000 to 11:1:000"]
    end

    it "marks a leading tone that steps to a final off the tonic" do
      expect(climax_marks(*%w[C4 E4 G4 A4 G4 B4 A4])).to eq ["6:1:000 to 7:1:000"]
    end

    it "marks a leading tone that leaps to the final" do
      expect(climax_marks(*%w[C4 E4 G4 F4 A4 G4 B4 C4])).to eq ["7:1:000 to 8:1:000"]
    end
  end

  context "with a descending melody that fails at its low point" do
    before do
      %w[C4 B3 G3 D3 E3 G3 B3 C4].each.with_index(1) { |pitch, bar| voice.place("#{bar}:1", :whole, pitch) }
    end

    it "marks the low point and not the tonic the line opens and closes on" do
      expect(assess(described_class, voice).marks.map(&:code)).to eq ["4:1:000 to 5:1:000"]
    end
  end

  # Salzer and Schachter: "The high point of a line should never be repeated"
  # (p. 8), and in the moving species "the climax itself should not be
  # repeated" (p. 43). No species-tradition source clears either shape.
  context "with Fux's liberties at the climax" do
    def climax_marks(figure)
      assess(described_class, fux_fifth_species_example(figure).counterpoint_voice).marks.map(&:code)
    end

    it "marks figure 84a, which opens on its peak and falls to D4, a seventh under the final's pitch class" do
      expect(climax_marks("84a")).to eq ["3:4:000 to 4:1:000"]
    end

    it "marks figure 87 upper, whose peak is re-approached by leap within one bar" do
      expect(climax_marks("87 upper counterpoint (scan only; no kern transcription)"))
        .to eq ["7:1:000 to 7:2:000", "7:3:000 to 8:2:000"]
    end
  end

  # "The upper counterpoint, like the cantus, should move to a high point for
  # the climax. The lower counterpoint, on the other hand, may employ either a
  # high point or a low point" (Salzer and Schachter, p. 20).
  context "with a line below its cantus firmus" do
    def climax_marks(cantus_firmus, abc)
      flow = HeadMusic::Notation::ABC.parse(
        species_abc(source: "example", cantus_firmus: cantus_firmus, counterpoint: abc)
      )
      assess(described_class, flow.counterpoint_voice).marks_count
    end

    it "accepts one low point where the high point returns" do
      expect(climax_marks("D4|F4|E4|D4|]", "D,2 F,2|D,2 A,,2|C,2 F,2|D,4|]")).to eq 0
    end

    it "marks the same line set above the cantus firmus" do
      expect(climax_marks("D4|F4|E4|D4|]", "d2 f2|d2 A2|c2 f2|d4|]")).to eq 2
    end

    it "marks the same line alone" do
      solo = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:Ddor\nD,2 F,2|D,2 A,,2|C,2 F,2|D,4|]\n").voices.first

      expect(assess(described_class, solo).marks_count).to eq 2
    end

    it "marks the same line beside a voice that never sounds" do
      silent = HeadMusic::Notation::ABC.parse(
        species_abc(source: "example", cantus_firmus: "z4|z4|z4|z4|]", counterpoint: "D,2 F,2|D,2 A,,2|C,2 F,2|D,4|]")
      )

      expect(assess(described_class, silent.counterpoint_voice).marks_count).to eq 2
    end

    it "marks the same line beside its own double, which lies neither above nor below it" do
      expect(climax_marks("D,2 F,2|D,2 A,,2|C,2 F,2|D,4|]", "D,2 F,2|D,2 A,,2|C,2 F,2|D,4|]")).to eq 2
    end

    it "marks a low point that returns as well" do
      expect(climax_marks("D4|F4|E4|D4|]", "D,2 F,2|A,,2 C,2|A,,2 F,2|D,4|]")).to eq 2
    end

    it "marks a low point dissonant with the tonic" do
      expect(climax_marks("D4|F4|E4|D4|]", "F,2 A,2|G,2 E,2|F,2 A,2|F,4|]")).to eq 2
    end

    it "accepts the low point of a voice that mostly lies above, where it crosses beneath to sound lowest" do
      flow = chord_flow("e|d|B|C|D|e|d|c|]", "C|B,|D|E|B,|C|B,|C|]")
      expect(assess(described_class, flow.voices.first).marks_count).to eq 0
    end

    it "marks that voice where the other holds a note beneath its low point" do
      flow = chord_flow("e|d|B|C|D|e|d|c|]", "C|B,|D|B,|B,|C|B,|C|]")
      expect(assess(described_class, flow.voices.first).marks_count).to eq 2
    end

    it "marks a low point sounded twice, where the other voice lies beneath it once" do
      flow = chord_flow("e|d|B|C|D|C|e|d|c|]", "C|B,|D|E|F|B,|C|B,|C|]")
      expect(assess(described_class, flow.voices.first).marks_count).to be_positive
    end

    it "marks the low point of a voice that mostly lies below, where another voice crosses beneath it" do
      flow = chord_flow("g|f|B,,|g|f|g|f|e|]", "E|D|C,|E|D|E|D|C|]")
      expect(assess(described_class, flow.voices.last).marks_count).to eq 3
    end

    it "accepts a middle voice's low point where it sounds beneath both others" do
      flow = chord_flow("g|f|g|a|g|a|g|g|]", "e|d|B|C|D|e|d|c|]", "C|B,|D|E|B,|C|B,|C|]")
      expect(assess(described_class, flow.voices[1]).marks_count).to eq 0
    end

    it "accepts Salzer and Schachter's Example 5-21d, which falls to B flat once" do
      expect(assess(described_class, salzer_schachter_fifth_species_example("d").counterpoint_voice)).to be_adherent
    end
  end

  # Recorded verdicts on the upper counterpoints of Example 5-21, each against
  # the authors' own rule that "the climax itself should not be repeated"
  # (p. 43), or against the tonic.
  context "with Salzer and Schachter's liberties at the climax" do
    def climax_marks(letter)
      assess(described_class, salzer_schachter_fifth_species_example(letter).counterpoint_voice).marks.map(&:code)
    end

    it "marks Example 5-21a, whose peak E5 returns as the upper neighbor of the next suspension" do
      expect(climax_marks("a")).to eq ["3:3:000 to 4:2:000", "5:2:000 to 5:2:480"]
    end

    it "marks Example 5-21c, whose peak F5 is the seventh step, held as a suspension" do
      expect(climax_marks("c")).to eq ["5:3:000 to 6:3:000"]
    end

    it "marks Example 5-21e, whose phrygian line closes on its peak" do
      expect(climax_marks("e")).to eq ["3:3:000 to 4:2:000", "9:1:000 to 10:1:000"]
    end
  end
end
