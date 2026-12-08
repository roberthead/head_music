require "spec_helper"

# Page numbers are Kennan's, Counterpoint: Based on Eighteenth-Century
# Practice, 3rd ed.
describe HeadMusic::Style::Guidelines::KeepOneVoiceMoving do
  let(:meter) { "4/4" }
  let(:unit) { "1/4" }
  let(:flow) do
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
  let(:upper_voice) { flow.voices.first }
  let(:lower_voice) { flow.voices.last }
  let(:marked_spans) { [upper_voice, lower_voice].map { |voice| spans_marked_in(voice) } }

  def spans_marked_in(voice)
    assess(described_class, voice).marks.map(&:code)
  end

  def pitches_marked_in(voice)
    assess(described_class, voice).marks.map { |mark| mark.voice_events.map { |note| note.pitch.to_s }.sort }
  end

  shared_examples "no marks in either voice" do
    it "marks neither voice" do
      expect(marked_spans).to eq [[], []]
    end
  end

  it "is a weak preference" do
    expect(described_class.strength).to eq :weak
  end

  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  context "with a voice alone" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nc4|d e f2|]\n") }

    it "marks nothing" do
      expect(spans_marked_in(flow.voices.first)).to eq []
    end
  end

  context "with one voice moving while the other holds (p. 17)" do
    let(:upper) { "e4|d c B c|c4|]" }
    let(:lower) { "C D E F|G4|C4|]" }

    it_behaves_like "no marks in either voice"
  end

  describe "three voices" do
    let(:flow) do
      HeadMusic::Notation::ABC.parse(<<~ABC)
        X:1
        M:4/4
        L:1/4
        K:C
        V:upper
        e d c d|e3 d|c B c d|c4|]
        V:middle
        #{middle}
        V:lower
        C B, A, B,|C3 B,|A, G, A, B,|C4|]
      ABC
    end

    context "with a third voice moving while two halt" do
      let(:middle) { "G F E F|G F E F|E D E F|E4|]" }

      it "marks no voice, since one keeps the rhythm going (p. 28)" do
        expect(flow.voices.map { |voice| spans_marked_in(voice) }).to eq [[], [], []]
      end
    end

    context "with all three halting" do
      let(:middle) { "G F E F|G3 F|E D E F|E4|]" }

      it "marks the halt once, on the notes of all three, whichever voice asks" do
        expect(flow.voices.map { |voice| pitches_marked_in(voice) }.uniq).to eq [[%w[C4 E5 G4]]]
      end

      it "marks it once for the flow" do
        item = HeadMusic::Style::GuideItem.new(described_class)

        expect(item.assess_flow(flow, :secondary, voices: flow.voices).marks.length).to eq 1
      end
    end
  end

  describe "the length of a halt" do
    context "with every attack one unit after the last" do
      let(:upper) { "e d c d|e4|]" }
      let(:lower) { "C B, A, B,|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with both voices holding for two units, a brief slackening" do
      let(:upper) { "e d c2|d c B c|c4|]" }
      let(:lower) { "C B, A,2|B, A, G, A,|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with both voices holding for three units" do
      let(:upper) { "e d c d|e3 d|c B c d|c4|]" }
      let(:lower) { "C B, A, B,|C3 B,|A, G, A, B,|C4|]" }

      it "marks the span in both voices" do
        expect(marked_spans).to eq [["2:1:000 to 2:4:000"], ["2:1:000 to 2:4:000"]]
      end

      it "marks the notes both voices hold, from either voice" do
        expect([upper_voice, lower_voice].map { |voice| pitches_marked_in(voice) }).to eq [[%w[C4 E5]], [%w[C4 E5]]]
      end
    end

    context "with the notes of one voice changing under the other's halt" do
      let(:upper) { "e d c d|e3 d|e4|]" }
      let(:lower) { "C B, A, B,|C z2 B,|C4|]" }

      it "marks the notes that sound in the span and not the ones around it" do
        expect([upper_voice, lower_voice].map { |voice| pitches_marked_in(voice) }).to eq [[%w[C4 E5]], [%w[C4 E5]]]
      end
    end
  end

  describe "the unit of motion" do
    context "with a half note in both voices where eighths have been running" do
      let(:upper) { "e/ d/ c/ d/ e2|d/ c/ B/ c/ d/ c/ B/ c/|c4|]" }
      let(:lower) { "C/ B,/ A,/ B,/ C2|B,/ A,/ G,/ A,/ B,/ A,/ G,/ A,/|C4|]" }

      it "marks the half note, which quarters would have let pass" do
        expect(marked_spans).to eq [["1:3:000 to 2:1:000"], ["1:3:000 to 2:1:000"]]
      end
    end

    context "with eighths and quarters filling as much of the bar before a dotted quarter" do
      let(:upper) { "e/ d/ c e/ d/ c|e3/2 d/ c/ B/ c/ d/|e/ d/ c/ d/ e/ d/ c/ d/|e/ d/ c/ d/ e/ d/ c/ d/|c4|]" }
      let(:lower) { "C/ B,/ A, C/ B,/ A,|C3/2 B,/ A,/ G,/ A,/ B,/|C/ B,/ A,/ B,/ C/ B,/ A,/ B,/|C/ B,/ A,/ B,/ C/ B,/ A,/ B,/|C4|]" }

      it "takes the eighth for the unit, and marks three of them without a new note" do
        expect(marked_spans).to eq [["2:1:000 to 2:2:480"], ["2:1:000 to 2:2:480"]]
      end
    end

    context "with a long note in both voices before any motion has begun" do
      let(:upper) { "e2 d/ c/ B/ c/|d/ c/ B/ c/ d/ c/ B/ c/|d/ c/ B/ c/ d/ c/ B/ c/|c4|]" }
      let(:lower) { "C2 B,/ A,/ G,/ A,/|B,/ A,/ G,/ A,/ B,/ A,/ G,/ A,/|B,/ A,/ G,/ A,/ B,/ A,/ G,/ A,/|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a half note in both voices where quarters run and two eighths pass" do
      let(:upper) { "c d e/ f/ g|a2 g f|e d c d|e d c d|c4|]" }
      let(:lower) { "C D E/ F/ G|A2 G F|E D C D|E D C D|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a half note after a half, a quarter, and two eighths" do
      let(:upper) { "e2 d c/ B/|c2 d e|d c B c|d c B c|c4|]" }
      let(:lower) { "C2 B, A,/ G,/|A,2 B, C|B, A, G, A,|B, A, G, A,|C4|]" }

      it "takes the half for the unit, which fills most of the bar, and marks nothing" do
        expect(marked_spans).to eq [[], []]
      end
    end

    context "with a half note after a bar of quarters, sixteenths having run before that" do
      let(:unit) { "1/16" }
      let(:upper) { "c d e f g f e d c d e f g f e d|c d e f g f e d c d e f g f e d|c4 d4 e4 f4|g8 f e d c d e f|c d e f g f e d c d e f g f e d|c d e f g f e d c d e f g f e d|c16|]" }
      let(:lower) { "C4 D4 E4 F4|C4 D4 E4 F4|C4 D4 E4 F4|C8 D4 E4|C4 D4 E4 F4|C4 D4 E4 F4|C16|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a half note before a bar of quarters, sixteenths running after that" do
      let(:unit) { "1/16" }
      let(:upper) { "c d e f g f e d c d e f g f e d|c d e f g f e d c8|c4 d4 e4 f4|c d e f g f e d c d e f g f e d|c d e f g f e d c d e f g f e d|c d e f g f e d c d e f g f e d|c16|]" }
      let(:lower) { "C4 D4 E4 F4|C4 D4 E8|C4 D4 E4 F4|C4 D4 E4 F4|C4 D4 E4 F4|C4 D4 E4 F4|C16|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with two bars of quarters before sixteenths begin" do
      let(:unit) { "1/16" }
      let(:upper) { "c4 d4 e4 f4|g4 f4 e4 d4|c d e f g f e d c d e f g f e d|c d e f g f e d c d e f g f e d|c16|]" }
      let(:lower) { "C4 D4 E4 F4|G4 F4 E4 D4|C4 D4 E4 F4|G4 F4 E4 D4|C16|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with sixteenths that slow to quarters in both voices" do
      let(:unit) { "1/16" }
      let(:upper) { "c d e f g f e d c d e f g f e d|c4 d4 e4 f4|g4 f4 e4 d4|c4 d4 e4 d4|c16|]" }
      let(:lower) { "C4 D4 E4 F4|G4 F4 E4 D4|C4 D4 E4 F4|G4 F4 E4 D4|C16|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with one quarter in both voices where sixteenths run before and after" do
      let(:unit) { "1/16" }
      let(:upper) { "c d e f g f e d c d e f g f e d|c4 d e f g f e d c d e f|g f e d c d e f g f e d c d e f|c16|]" }
      let(:lower) { "C4 D4 E4 F4|G4 F4 E4 D4|C4 D4 E4 F4|C16|]" }

      it "marks the quarter, which the motion on neither side explains" do
        expect(marked_spans).to eq [["2:1:000 to 2:2:000"], ["2:1:000 to 2:2:000"]]
      end
    end

    context "with two voices that move in whole notes throughout" do
      let(:upper) { "e4|d4|c4|d4|e4|]" }
      let(:lower) { "C4|B,4|A,4|B,4|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a dotted eighth in both voices among sixteenths in 3/8" do
      let(:meter) { "3/8" }
      let(:unit) { "1/16" }
      let(:upper) { "e d c d e d|c3 d c d|e6|]" }
      let(:lower) { "C B, A, B, C B,|A,3 B, A, B,|C6|]" }

      it "marks the span in both voices" do
        expect(marked_spans).to eq [["2:1:000 to 2:2:240"], ["2:1:000 to 2:2:240"]]
      end
    end

    context "with an eighth in both voices among sixteenths in 3/8" do
      let(:meter) { "3/8" }
      let(:unit) { "1/16" }
      let(:upper) { "e d c d e d|c2 e d c d|e6|]" }
      let(:lower) { "C B, A, B, C B,|A,2 C B, A, B,|C6|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a dotted quarter in both voices among eighths in 9/8" do
      let(:meter) { "9/8" }
      let(:unit) { "1/8" }
      let(:upper) { "e d c d e d c d e|d3 c d e d c d|e9|]" }
      let(:lower) { "C B, A, B, C B, A, B, C|B,3 A, B, C B, A, B,|C9|]" }

      it "marks the span in both voices" do
        expect(marked_spans).to eq [["2:1:000 to 2:4:000"], ["2:1:000 to 2:4:000"]]
      end
    end

    context "with a quarter in both voices among eighths in 9/8" do
      let(:meter) { "9/8" }
      let(:unit) { "1/8" }
      let(:upper) { "e d c d e d c d e|d2 e c d e d c d|e9|]" }
      let(:lower) { "C B, A, B, C B, A, B, C|B,2 C A, B, C B, A, B,|C9|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "a change of meter" do
    context "with quarters running from 3/4 into 4/4" do
      let(:meter) { "3/4" }
      let(:upper) { "c d e|f e d|[M:4/4] c d e f|g f e d|c d e f|c4|]" }
      let(:lower) { "C D E|F E D|[M:4/4] C D E F|G F E D|C D E F|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a whole note in both voices before the meter changes to 3/4" do
      let(:upper) { "c d e f|g f e d|c d e f|g4|[M:3/4] c d e|f e d|c d e|f e d|c3|]" }
      let(:lower) { "C D E F|G F E D|C D E F|G4|[M:3/4] C D E|F E D|C D E|F E D|C3|]" }

      it "marks the whole note in both voices" do
        expect(marked_spans).to eq [["4:1:000 to 5:1:000"], ["4:1:000 to 5:1:000"]]
      end
    end
  end

  describe "rests" do
    context "with both voices resting for two beats after a quarter" do
      let(:upper) { "e d z2|c d e f|e4|]" }
      let(:lower) { "C B, z2|A, B, C D|C4|]" }

      it "marks the span from the last attack, as it would a held note" do
        expect(marked_spans).to eq [["1:2:000 to 2:1:000"], ["1:2:000 to 2:1:000"]]
      end
    end

    context "with one voice resting while the other holds" do
      let(:upper) { "e c3|d c B c|c4|]" }
      let(:lower) { "C z3|B, A, G, A,|C4|]" }

      it "marks the span in both voices" do
        expect(marked_spans).to eq [["1:2:000 to 2:1:000"], ["1:2:000 to 2:1:000"]]
      end

      it "marks the held note from either voice, the silent one having none" do
        expect([upper_voice, lower_voice].map { |voice| pitches_marked_in(voice) }).to eq [[["C5"]], [["C5"]]]
      end
    end

    context "with a companion that never sounds" do
      let(:upper) { "e d c d|e3 d|c B c d|c4|]" }
      let(:lower) { "z4|z4|z4|z4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with one voice resting while the other moves" do
      let(:upper) { "e d c d|e4|]" }
      let(:lower) { "C B, z2|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with one voice ending before the other halts" do
      let(:upper) { "e d c d|e d c d|e3 d|c B c d|c4|]" }
      let(:lower) { "C B, A, B,|C4|]" }

      it "marks the halt in both voices" do
        expect(marked_spans).to eq [["3:1:000 to 3:4:000"], ["3:1:000 to 3:4:000"]]
      end

      it "marks the note that sounds, from either voice" do
        expect([upper_voice, lower_voice].map { |voice| pitches_marked_in(voice) }).to eq [[["E5"]], [["E5"]]]
      end
    end

    context "with rests before the first attack" do
      let(:upper) { "z4|z2 e d|e4|]" }
      let(:lower) { "z4|z2 C B,|C4|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "ties" do
    context "with a note tied through a beat on which nothing else is struck" do
      let(:upper) { "e d c d|e2- e d|c B c d|e4|]" }
      let(:lower) { "C D E F|C3 B,|A, G, A, B,|C4|]" }

      it "does not count the tied note as an attack" do
        expect(marked_spans).to eq [["2:1:000 to 2:4:000"], ["2:1:000 to 2:4:000"]]
      end

      it "marks the tied note once, beside the other voice's" do
        expect([upper_voice, lower_voice].map { |voice| pitches_marked_in(voice) }).to eq [[%w[C4 E5]], [%w[C4 E5]]]
      end
    end

    context "with the same note struck again" do
      let(:upper) { "e d c d|e2 e d|c B c d|e4|]" }
      let(:lower) { "C D E F|C3 B,|A, G, A, B,|C4|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "the final arrival (p. 76)" do
    context "with the motion stopped in both voices at the beginning of the last measure" do
      let(:upper) { "e d c B|c4|]" }
      let(:lower) { "C D E G|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with the motion carried through to the last strong beat" do
      let(:upper) { "e d c B|c4|]" }
      let(:lower) { "C D E G|E/ D/ C/ B,/ C2|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with both voices holding into the final arrival" do
      let(:upper) { "e d c d|e d3|c4|]" }
      let(:lower) { "C D E F|G F3|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with both voices holding and then a short note before the final arrival (p. 28, Example 16c)" do
      let(:meter) { "3/8" }
      let(:unit) { "1/16" }
      let(:upper) { "e d c d e d|d g e3 d|d6|]" }
      let(:lower) { "C B, A, B, C B,|F, G, A,4|D,6|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a halt a whole bar before the final arrival" do
      let(:upper) { "e d c d|e3 d|c4|]" }
      let(:lower) { "C D E F|G3 F|C4|]" }

      it "marks the halt, which the arrival does not excuse" do
        expect(marked_spans).to eq [["2:1:000 to 2:4:000"], ["2:1:000 to 2:4:000"]]
      end
    end
  end
end
