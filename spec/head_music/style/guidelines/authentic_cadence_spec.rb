require "spec_helper"

describe HeadMusic::Style::Guidelines::AuthenticCadence do
  let(:key) { "C" }
  let(:flow) do
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/4
      K:#{key}
      V:upper
      #{upper}
      V:lower
      #{lower}
    ABC
  end
  let(:upper_voice) { flow.voices.first }
  let(:lower_voice) { flow.voices.last }
  let(:marks) { [upper_voice, lower_voice].map { |voice| assess(described_class, voice).marks.map(&:code) } }

  shared_examples "an authentic cadence" do
    it "marks neither voice" do
      expect(marks).to eq [[], []]
    end

    it "keeps the sentence that asks for the cadence" do
      expect(assess(described_class, upper_voice).violation_key).to eq "guidelines.authentic_cadence.violations.default"
    end
  end

  shared_examples "no authentic cadence" do
    it "marks the last two notes of each voice" do
      expect(marks.map(&:length)).to eq [1, 1]
    end

    it "asks for the cadence" do
      expect(assess(described_class, upper_voice).violation_key).to eq "guidelines.authentic_cadence.violations.default"
    end

    it "asks for it from the lower voice too" do
      expect(assess(described_class, lower_voice).violation_key).to eq "guidelines.authentic_cadence.violations.default"
    end
  end

  it "is judged for the pair of voices" do
    expect(described_class.scope).to eq :texture
  end

  describe "the mark" do
    let(:upper) { "e d c B|c4|]" }
    let(:lower) { "C F E D|C4|]" }
    let(:closing_notes) { (upper_voice.notes.last(2) + lower_voice.notes.last(2)).to_set }

    def marked(voice)
      assess(described_class, voice).marks.map { |mark| [mark.code, mark.voice_events.to_set] }
    end

    it "covers the last two notes of both voices" do
      expect(marked(upper_voice)).to eq [["1:4:000 to 3:1:000", closing_notes]]
    end

    it "is the same from the lower voice" do
      expect(marked(lower_voice)).to eq marked(upper_voice)
    end

    context "with a rest closing the lower voice" do
      let(:lower) { "C F E D|C2 z2|]" }

      it "marks the notes, not the rest" do
        expect(marked(lower_voice).first.last).to eq closing_notes
      end
    end

    context "with voices of unequal length" do
      let(:upper) { "e d c B|c4|c4|]" }

      it "spans from the earliest of the four notes to the latest end" do
        expect(marked(lower_voice)).to eq [["1:4:000 to 4:1:000", closing_notes]]
      end

      it "is the same from the longer voice" do
        expect(marked(upper_voice)).to eq marked(lower_voice)
      end
    end
  end

  context "with a silent companion" do
    let(:upper) { "e d c B|c4|]" }
    let(:lower) { "z4|z4|]" }

    it "marks neither voice" do
      expect(marks).to eq [[], []]
    end
  end

  # Only the pair decides which voice is the bass: the middle voice is the
  # bass under the upper voice, though a third voice lies below it.
  context "with a third voice below the cadencing pair" do
    let(:flow) do
      HeadMusic::Notation::ABC.parse(<<~ABC)
        X:1
        M:4/4
        L:1/4
        K:C
        V:upper
        e d c B|c4|]
        V:middle
        C F G G,|C4|]
        V:drone
        C,4|C,4|]
      ABC
    end
    let(:middle_voice) { flow.voices[1] }

    it "marks only the pair with the drone, which has no fifth degree" do
      marked = assess(described_class, middle_voice).marks.map { |mark| mark.voice_events.map(&:voice).uniq }
      expect(marked).to eq [[middle_voice, flow.voices.last]]
    end
  end

  context "with the leading tone rising to the tonic over a bass moving from the fifth degree" do
    let(:upper) { "e d c B|c4|]" }
    let(:lower) { "C F G G,|C4|]" }

    it_behaves_like "an authentic cadence"
  end

  context "with the second degree falling to the tonic" do
    let(:upper) { "e f e d|c4|]" }
    let(:lower) { "C D G G,|C4|]" }

    it_behaves_like "an authentic cadence"
  end

  context "with the lower voice written first" do
    let(:upper) { "C F G G,|C4|]" }
    let(:lower) { "e d c B|c4|]" }

    it_behaves_like "an authentic cadence"
  end

  context "with a bass stepping to the tonic (the clausula vera)" do
    let(:upper) { "e d c B|c4|]" }
    let(:lower) { "C F E D|C4|]" }

    it_behaves_like "no authentic cadence"

    it "spans the last two notes" do
      expect(marks).to eq [["1:4:000 to 3:1:000"], ["1:4:000 to 3:1:000"]]
    end
  end

  context "with the fifth degree under the leading tone but not before the tonic" do
    let(:upper) { "e d B2|c4|]" }
    let(:lower) { "C F G D|C4|]" }

    it_behaves_like "no authentic cadence"
  end

  context "with the bass passing through the third on its way to the tonic" do
    let(:upper) { "e d c B|c4|]" }
    let(:lower) { "C F G2|E2 C2|]" }

    it_behaves_like "no authentic cadence"
  end

  context "with the upper voice stepping to the third" do
    let(:upper) { "e d c f|e c3|]" }
    let(:lower) { "C F G G,|C4|]" }

    it_behaves_like "no authentic cadence"
  end

  context "with the upper voice arriving after the bass" do
    let(:upper) { "e d c B|z c3|]" }
    let(:lower) { "C F G G,|C4|]" }

    it_behaves_like "no authentic cadence"
  end

  context "with the upper voice holding the tonic into the arrival" do
    let(:upper) { "e d B c-|c4|]" }
    let(:lower) { "C F G2|C4|]" }

    it_behaves_like "no authentic cadence"
  end

  context "with the upper voice leaping to the tonic" do
    let(:upper) { "e d c G|c4|]" }
    let(:lower) { "C F G G,|C4|]" }

    it_behaves_like "no authentic cadence"
  end

  describe "the approach and the fifth degree" do
    context "with the second degree ending as the last fifth degree begins" do
      let(:upper) { "e d2 c|c4|]" }
      let(:lower) { "C G F G|C4|]" }

      it_behaves_like "an authentic cadence"
    end

    context "with the second degree over other bass notes" do
      let(:upper) { "e d2 c|c4|]" }
      let(:lower) { "C E F G|C4|]" }

      it_behaves_like "no authentic cadence"
    end

    context "with the fifth degree before the second degree and after it, never under it" do
      let(:upper) { "e d c2|c4|]" }
      let(:lower) { "G F E G|C4|]" }

      it_behaves_like "no authentic cadence"
    end
  end

  describe "an anticipation of the tonic" do
    context "with one between the approach and the arrival" do
      let(:upper) { "e d B c|c4|]" }
      let(:lower) { "C F G2|C4|]" }

      it_behaves_like "an authentic cadence"
    end

    context "with the tonic sounded twice before the arrival" do
      let(:upper) { "e B c c|c4|]" }
      let(:lower) { "C G3|C4|]" }

      it_behaves_like "no authentic cadence"
    end
  end

  describe "after the arrival" do
    context "with the tonic triad broken in both voices" do
      let(:upper) { "e d c B|c G E C|]" }
      let(:lower) { "C F G G,|C, E, G, C|]" }

      it_behaves_like "an authentic cadence"
    end

    context "with a note outside the tonic triad" do
      let(:upper) { "e d c B|c d e c|]" }
      let(:lower) { "C F G G,|C4|]" }

      it_behaves_like "no authentic cadence"
    end

    context "with the upper voice ending on the third" do
      let(:upper) { "e d c B|c e3|]" }
      let(:lower) { "C F G G,|C4|]" }

      it_behaves_like "no authentic cadence"
    end

    context "with the lower voice ending on the fifth" do
      let(:upper) { "e d c B|c4|]" }
      let(:lower) { "C F G G,|C2 G,2|]" }

      it_behaves_like "no authentic cadence"
    end
  end

  describe "the leading tone in minor" do
    let(:key) { "Am" }
    let(:lower) { "A, D E E,|A,4|]" }

    context "when raised" do
      let(:upper) { "c B A ^G|A4|]" }

      it_behaves_like "an authentic cadence"
    end

    context "when left a whole step below the tonic" do
      let(:upper) { "c B A G|A4|]" }

      it "marks both voices" do
        expect(marks.map(&:length)).to eq [1, 1]
      end

      it "asks for the leading tone to be raised" do
        expect(assess(described_class, upper_voice).violation_key).to eq described_class::UNRAISED_VIOLATION_KEY
      end
    end

    context "with the second degree falling a whole step" do
      let(:upper) { "c d c B|A4|]" }

      it_behaves_like "an authentic cadence"
    end
  end

  context "with a voice alone" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\ne d c B|c4|]\n") }

    it "marks nothing" do
      expect(assess(described_class, flow.voices.first).marks).to eq []
    end
  end

  it "lowers the grade by one mark and does not end it" do
    flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:upper\ne d c B|c4|]\nV:lower\nC F E D|C4|]\n")
    expect(assess(described_class, flow.voices.first).fitness).to eq HeadMusic::PENALTY_FACTOR
  end

  it "names both of its violation sentences" do
    expect(described_class.violation_keys).to eq [
      "guidelines.authentic_cadence.violations.default",
      described_class::UNRAISED_VIOLATION_KEY
    ]
  end
end
