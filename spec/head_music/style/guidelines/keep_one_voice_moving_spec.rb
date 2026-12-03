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
    assess(described_class, voice).marks.map { |mark| mark.voice_events.map { |note| note.pitch.to_s } }
  end

  shared_examples "no marks in either voice" do
    it "marks neither voice" do
      expect(marked_spans).to eq [[], []]
    end
  end

  it "is a weak preference" do
    expect(described_class.strength).to eq :weak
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

  context "with a third voice moving while two halt" do
    let(:flow) do
      HeadMusic::Notation::ABC.parse(<<~ABC)
        X:1
        M:4/4
        L:1/4
        K:C
        V:upper
        e d c2|d c B c|c4|]
        V:middle
        G F E F|G F D E|E4|]
        V:lower
        C B, A,2|B, A, G,2|C4|]
      ABC
    end

    it_behaves_like "no marks in either voice"
  end

  describe "the length of a halt" do
    context "with both voices holding for one beat" do
      let(:upper) { "e d c d|e4|]" }
      let(:lower) { "C B, A, B,|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with both voices holding for a beat and a half" do
      let(:upper) { "e3/2 d/ c d|e4|]" }
      let(:lower) { "C2 A, B,|C4|]" }

      it "marks the span in both voices" do
        expect(marked_spans).to eq [["1:1:000 to 1:2:480"], ["1:1:000 to 1:2:480"]]
      end
    end

    context "with both voices holding for two beats inside the piece" do
      let(:upper) { "e d c2|d c B c|c4|]" }
      let(:lower) { "C B, A,2|B, A, G,2|C4|]" }

      it "marks the span in both voices" do
        expect(marked_spans).to eq [["1:3:000 to 2:1:000"], ["1:3:000 to 2:1:000"]]
      end

      it "marks the note each voice holds" do
        expect([upper_voice, lower_voice].map { |voice| pitches_marked_in(voice) }).to eq [[["C5"]], [["A3"]]]
      end
    end

    context "with the notes of one voice changing under the other's halt" do
      let(:upper) { "e d c2|d4|]" }
      let(:lower) { "C B, A, z|B,4|]" }

      it "marks the note that sounds in the span and not the ones around it" do
        expect(pitches_marked_in(lower_voice)).to eq [["A3"]]
      end
    end
  end

  describe "rests" do
    context "with both voices resting for two beats" do
      let(:upper) { "e d z2|c d e f|e4|]" }
      let(:lower) { "C B, z2|A, B, C D|C4|]" }

      it "marks the span from the last attack, as it would a held note" do
        expect(marked_spans).to eq [["1:2:000 to 2:1:000"], ["1:2:000 to 2:1:000"]]
      end
    end

    context "with one voice resting while the other holds" do
      let(:upper) { "e d c2|d c B c|c4|]" }
      let(:lower) { "C B, z2|B, A, G,2|C4|]" }

      it "marks the span in both voices" do
        expect(marked_spans).to eq [["1:3:000 to 2:1:000"], ["1:3:000 to 2:1:000"]]
      end

      it "marks no note in the voice that is silent" do
        expect(pitches_marked_in(lower_voice)).to eq [[]]
      end
    end

    context "with one voice resting while the other moves" do
      let(:upper) { "e d c d|e4|]" }
      let(:lower) { "C B, z2|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with rests before the first attack" do
      let(:upper) { "z4|z2 e d|e4|]" }
      let(:lower) { "z4|z2 C B,|C4|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "ties" do
    context "with a note tied through a beat on which nothing else is struck" do
      let(:upper) { "e- e d c|e4|]" }
      let(:lower) { "C2 B, A,|C4|]" }

      it "does not count the tied note as an attack" do
        expect(marked_spans).to eq [["1:1:000 to 1:3:000"], ["1:1:000 to 1:3:000"]]
      end
    end

    context "with the same note struck again" do
      let(:upper) { "e e d c|e4|]" }
      let(:lower) { "C2 B, A,|C4|]" }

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

    context "with a halt just before the final arrival" do
      let(:upper) { "e d c2|c4|]" }
      let(:lower) { "C D E2|C4|]" }

      it "marks the halt, which the arrival does not excuse" do
        expect(marked_spans).to eq [["1:3:000 to 2:1:000"], ["1:3:000 to 2:1:000"]]
      end
    end
  end

  describe "the beat of the meter" do
    context "with a quarter held in both voices in 3/8, two beats" do
      let(:meter) { "3/8" }
      let(:unit) { "1/8" }
      let(:upper) { "e d c|d2 c|d3|]" }
      let(:lower) { "C B, A,|B,2 A,|B,3|]" }

      it "marks the span in both voices" do
        expect(marked_spans).to eq [["2:1:000 to 2:3:000"], ["2:1:000 to 2:3:000"]]
      end
    end

    context "with an eighth held in both voices in 3/8, one beat" do
      let(:meter) { "3/8" }
      let(:unit) { "1/8" }
      let(:upper) { "e d c|d e c|d3|]" }
      let(:lower) { "C B, A,|B, C A,|B,3|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a dotted quarter held in both voices in 9/8, one beat" do
      let(:meter) { "9/8" }
      let(:unit) { "1/8" }
      let(:upper) { "e3 d3 c B c|d9|]" }
      let(:lower) { "C3 B,3 A, G, A,|B,9|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a half held in both voices in 9/8, a beat and a third" do
      let(:meter) { "9/8" }
      let(:unit) { "1/8" }
      let(:upper) { "e3 d4 B c|d9|]" }
      let(:lower) { "C3 B,4 G, A,|B,9|]" }

      it "marks the span in both voices" do
        expect(marked_spans).to eq [["1:4:000 to 1:8:000"], ["1:4:000 to 1:8:000"]]
      end
    end
  end
end
