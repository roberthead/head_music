require "spec_helper"

# Kennan, Counterpoint: Based on Eighteenth-Century Practice, 3rd ed., p. 23.
describe HeadMusic::Style::Guidelines::AvoidDoubledLeadingTone do
  let(:flow) do
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:#{meter}
      L:#{unit}
      K:#{key}
      V:upper
      #{upper}
      V:lower
      #{lower}
    ABC
  end
  let(:meter) { "4/4" }
  let(:unit) { "1/4" }
  let(:key) { "C" }
  let(:marked_positions) do
    flow.voices.map { |voice| assess(described_class, voice).marks.map { |mark| mark.start_position.to_s } }
  end

  shared_examples "no marks in either voice" do
    it "marks neither voice" do
      expect(marked_positions).to eq [[], []]
    end
  end

  context "with a voice alone" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\ng2 b2|c'4|]\n") }

    it "marks nothing" do
      expect(assess(described_class, flow.voices.first).marks).to eq []
    end
  end

  describe "the doubling" do
    context "when both voices strike the leading tone on a strong beat" do
      let(:upper) { "g2 b2|c'4|]" }
      let(:lower) { "E2 B,2|C4|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["1:3:000"], ["1:3:000"]]
      end

      it "costs each voice the penalty" do
        expect(assess(described_class, flow.voices.first).fitness).to eq HeadMusic::PENALTY_FACTOR
      end

      it "marks the two notes together, the same from either voice" do
        marked = flow.voices.map { |voice| assess(described_class, voice).marks.map { |mark| mark.voice_events.to_set } }

        expect(marked).to eq [[flow.voices.map { |voice| voice.note_at(HeadMusic::Content::Position.new(flow, "1:3")) }.to_set]] * 2
      end
    end

    context "when the two meet on it in unison" do
      let(:upper) { "g2 B2|c4|]" }
      let(:lower) { "E2 B2|c4|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["1:3:000"], ["1:3:000"]]
      end
    end

    context "when only one voice has the leading tone" do
      let(:upper) { "g2 b2|c'4|]" }
      let(:lower) { "E2 G,2|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "when the doubling falls on a weak beat" do
      let(:upper) { "g b c'2|]" }
      let(:lower) { "E B, C2|]" }

      it_behaves_like "no marks in either voice"
    end

    context "when the other voice rests under the leading tone" do
      let(:upper) { "g2 b2|c'4|]" }
      let(:lower) { "E2 z2|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "when the other voice has ended before the leading tone" do
      let(:upper) { "g2 a2|b2 c'2|]" }
      let(:lower) { "E2 F2|]" }

      it_behaves_like "no marks in either voice"
    end

    context "when the other voice is silent throughout" do
      let(:upper) { "g2 b2|c'4|]" }
      let(:lower) { "z4|z4|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "the leading tone" do
    context "when one voice spells the pitch as the lowered tonic" do
      let(:upper) { "g2 _c'2|_b4|]" }
      let(:lower) { "E2 B,2|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with the raised seventh degree of a minor key" do
      let(:key) { "Cm" }
      let(:upper) { "g2 =b2|c'4|]" }
      let(:lower) { "E2 =B,2|C4|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["1:3:000"], ["1:3:000"]]
      end
    end

    context "with the unraised seventh degree of a minor key" do
      let(:key) { "Cm" }
      let(:upper) { "g2 b2|c'4|]" }
      let(:lower) { "E2 B,2|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a sharp leading tone" do
      let(:key) { "A" }
      let(:upper) { "e2 g2|a4|]" }
      let(:lower) { "E2 G,2|A,4|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["1:3:000"], ["1:3:000"]]
      end
    end

    context "with the seventh degree of another key than the piece's" do
      let(:upper) { "a2 ^f2|g4|]" }
      let(:lower) { "D2 ^F,2|G,4|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  # Bars 3 to 8 are in G major, which KeyFinder reads as a region between two
  # in C major.
  describe "the key in force" do
    let(:regions) do
      HeadMusic::Analysis::KeyFinder.new(flow, home: HeadMusic::Rudiment::Key.get("C major"), change_penalty: 0.5).regions
    end

    context "when a passage that has modulated doubles its own leading tone" do
      let(:upper) { "c e g c'|f e d c|d ^f g b|a g ^f d|g b d ^f|g d ^f g|g d ^f2|g2 d2|e f g e|f d B d|c4|]" }
      let(:lower) { "C2 E2|F,2 G,2|G,2 B,2|D2 D2|G,2 B,2|G,2 D2|G,2 ^F,2|G,2 B,2|C2 C2|F,2 G,2|C4|]" }

      it "is read in C major, G major, and C major" do
        expect(regions.map { |region| [region.bar_number, region.key.name] }).to eq [[1, "C major"], [3, "G major"], [9, "C major"]]
      end

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["7:3:000"], ["7:3:000"]]
      end
    end

    context "when the piece's leading tone is doubled in the other key and again after the return" do
      let(:upper) { "c e g c'|f e d c|d ^f g b|a g ^f d|b2 d ^f|g d ^f g|g d a2|g2 d2|e f g e|f d B2|c4|]" }
      let(:lower) { "C2 E2|F,2 G,2|G,2 B,2|D2 D2|B,2 G,2|G,2 D2|G,2 ^F,2|G,2 B,2|C2 C2|F,2 B,2|C4|]" }

      it "is read in C major, G major, and C major" do
        expect(regions.map { |region| [region.bar_number, region.key.name] }).to eq [[1, "C major"], [3, "G major"], [9, "C major"]]
      end

      it "marks the doubling after the return and not the one in bar 5" do
        expect(marked_positions).to eq [["10:3:000"], ["10:3:000"]]
      end
    end

    context "when a two-bar passage ends on its dominant" do
      let(:upper) { "c2 b2|d'4|]" }
      let(:lower) { "E2 B,2|G,4|]" }

      it "is read in its notated key" do
        expect(marked_positions).to eq [["1:3:000"], ["1:3:000"]]
      end
    end

    # Salzer and Schachter's fifth-species counterpoint in G minor. Read from
    # G major it would pass through B flat major, whose leading tone is A.
    context "when a piece in a minor key doubles its second degree over the relative major's notes" do
      let(:key) { "Gm" }
      let(:upper) { "z2 G2|F2 B2-|B A/ G/ A B|c B A G|F2 f2-|f2 e2|d D G2-|G ^F/ =E/ ^F2|G4|]" }
      let(:lower) { "G,4|D4|C4|A,4|B,4|C4|B,4|A,4|G,4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "when the notated key is a mode with a minor third" do
      let(:key) { "Ddor" }
      let(:upper) { "a2 ^c'2|d'4|]" }
      let(:lower) { "F2 ^C2|D4|]" }

      it "reads the leading tone of the minor key on its tonic" do
        expect(marked_positions).to eq [["1:3:000"], ["1:3:000"]]
      end
    end

    context "when the notated key is a mode with a major third" do
      let(:key) { "Gmix" }
      let(:upper) { "d2 ^f2|g4|]" }
      let(:lower) { "B,2 ^F,2|G,4|]" }

      it "reads the leading tone of the major key on its tonic" do
        expect(marked_positions).to eq [["1:3:000"], ["1:3:000"]]
      end
    end
  end

  describe "stepping through in contrary motion (Example 10)" do
    context "when each voice steps to the note and on, one falling as the other rises" do
      let(:upper) { "d'2 c'2|b2 a2|]" }
      let(:lower) { "G2 A2|B2 c2|]" }

      it_behaves_like "no marks in either voice"
    end

    context "when the guide withdraws the exception, as Salzer and Schachter do among three voices (p. 30)" do
      let(:upper) { "c'2 b2|a4|]" }
      let(:lower) { "A,2 B,2|C4|]" }
      let(:strict) { flow.voices.map { |voice| assess(described_class, voice, passing: false) } }

      it_behaves_like "no marks in either voice"

      it "marks the note in each voice" do
        expect(strict.map { |assessment| assessment.marks.map { |mark| mark.start_position.to_s } }).to eq [["1:3:000"], ["1:3:000"]]
      end

      it "says so without offering the passing" do
        expect(strict.first.violation_key).to eq described_class.violation_key_for(:without_passing)
      end

      it "instructs without offering it" do
        item = HeadMusic::Style::GuideItem.new(described_class, {passing: false})
        expect(item.instruction).not_to eq HeadMusic::Style::GuideItem.new(described_class).instruction
      end
    end

    context "when one voice reaches the note by leap" do
      let(:upper) { "d'2 c'2|b2 a2|]" }
      let(:lower) { "G2 G2|B2 c2|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["2:1:000"], ["2:1:000"]]
      end
    end

    context "when one voice leaves the note by leap" do
      let(:upper) { "d'2 c'2|b2 a2|]" }
      let(:lower) { "G2 A2|B2 d2|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["2:1:000"], ["2:1:000"]]
      end
    end

    context "when both voices step through the same way" do
      let(:upper) { "g2 a2|b2 c'2|]" }
      let(:lower) { "G,2 A,2|B,2 C2|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["2:1:000"], ["2:1:000"]]
      end
    end

    context "when one voice turns back, so both leading tones rise to the tonic" do
      let(:upper) { "d'2 c'2|b2 c'2|]" }
      let(:lower) { "G2 A2|B2 c2|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["2:1:000"], ["2:1:000"]]
      end
    end

    context "when both voices turn back, moving contrarily but not through" do
      let(:upper) { "d'2 c'2|b2 c'2|]" }
      let(:lower) { "G2 A2|B2 A2|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["2:1:000"], ["2:1:000"]]
      end
    end

    context "when a rest comes before the note in one voice" do
      let(:upper) { "d'2 c'2|b2 a2|]" }
      let(:lower) { "G A z2|B2 c2|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["2:1:000"], ["2:1:000"]]
      end
    end

    context "when a rest comes after the note in one voice" do
      let(:upper) { "d'2 c'2|b2 a2|]" }
      let(:lower) { "G2 A2|B2 z2|c4|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["2:1:000"], ["2:1:000"]]
      end
    end
  end

  describe "a note held into the strong beat" do
    context "when one voice holds the leading tone into the beat the other strikes it on" do
      let(:upper) { "g b3|c'4|]" }
      let(:lower) { "E2 B,2|C4|]" }

      it "marks the two notes from where the earlier begins, the same from either voice" do
        expect(marked_positions).to eq [["1:2:000"], ["1:2:000"]]
      end
    end

    context "when one voice holds the leading tone over two strong beats the other strikes it on" do
      let(:upper) { "g4|b4|c'4|]" }
      let(:lower) { "E4|B,2 B,2|C4|]" }

      it "marks each doubling, the held note in both" do
        marks = flow.voices.map { |voice| assess(described_class, voice).marks.map { |mark| mark.voice_events.map { |event| event.position.to_s } } }

        expect(marks).to eq [[%w[2:1:000 2:1:000], %w[2:1:000 2:3:000]]] * 2
      end
    end

    context "when both voices tie the leading tone over a strong beat neither strikes" do
      let(:upper) { "g2 e b-|b2 c'2|]" }
      let(:lower) { "E2 C B,-|B,2 C2|]" }

      it "marks each tied note once, where it begins" do
        expect(marked_positions).to eq [["1:4:000"], ["1:4:000"]]
      end
    end

    context "when the held notes part before the strong beat" do
      let(:upper) { "g b2 c'|c'4|]" }
      let(:lower) { "E B, C2|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "when one voice joins the leading tone only after the strong beat" do
      let(:upper) { "g2 b2|c'4|]" }
      let(:lower) { "E2 G, B,|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "when both voices step through a tied doubling in contrary motion" do
      let(:upper) { "d'2 c' b-|b2 a2|]" }
      let(:lower) { "G2 A B-|B2 c2|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "the meter" do
    let(:unit) { "1/8" }

    context "with a doubling on the downbeat of 3/8" do
      let(:meter) { "3/8" }
      let(:upper) { "g e g|b c' c'|]" }
      let(:lower) { "E C E|B, C C|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["2:1:000"], ["2:1:000"]]
      end
    end

    context "with a doubling on the third eighth of 3/8" do
      let(:meter) { "3/8" }
      let(:upper) { "g e b|c'3|]" }
      let(:lower) { "E C B,|C3|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a doubling on the fourth eighth of 9/8" do
      let(:meter) { "9/8" }
      let(:upper) { "g e g b c' c' c'3|]" }
      let(:lower) { "E C E B, C C C3|]" }

      it "marks the note in each voice" do
        expect(marked_positions).to eq [["1:4:000"], ["1:4:000"]]
      end
    end

    context "with a doubling on the third eighth of 9/8" do
      let(:meter) { "9/8" }
      let(:upper) { "g e b c'3 c'3|]" }
      let(:lower) { "E C B, C3 C3|]" }

      it_behaves_like "no marks in either voice"
    end
  end
end
