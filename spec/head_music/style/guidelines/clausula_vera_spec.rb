require "spec_helper"

describe HeadMusic::Style::Guidelines::ClausulaVera do
  def flow_for(upper:, lower:, key: "Ddor")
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

  def assessments(flow)
    flow.voices.map { |voice| assess(described_class, voice) }
  end

  shared_examples "a clausula vera" do
    it "marks neither voice" do
      expect(assessments(flow)).to all(be_adherent)
    end
  end

  context "with the raised leading tone in the upper voice" do
    let(:flow) { flow_for(upper: "a4|^c4|d4|]", lower: "F4|E4|D4|]") }

    it_behaves_like "a clausula vera"
  end

  context "with the raised leading tone in the lower voice" do
    let(:flow) { flow_for(upper: "f4|e4|d4|]", lower: "A,4|^C4|D4|]") }

    it_behaves_like "a clausula vera"
  end

  context "with the leading tone attacked on beat 3 against the second degree" do
    let(:flow) { flow_for(upper: "a4|d2 ^c2|d4|]", lower: "F4|E4|D4|]") }

    it_behaves_like "a clausula vera"
  end

  context "with an unraised seventh in Dorian" do
    let(:flow) { flow_for(upper: "a4|c4|d4|]", lower: "F4|E4|D4|]") }

    it "marks the cadence in both voices" do
      expect(assessments(flow).map(&:adherent?)).to eq [false, false]
    end

    it "asks for the raise" do
      expect(assessments(flow).first.message).to include("Raise the leading tone")
    end
  end

  context "with Phrygian's whole step from the seventh against the half step from the second" do
    let(:flow) { flow_for(upper: "c4|d4|e4|]", lower: "A,4|F4|E4|]", key: "Ephr") }

    it_behaves_like "a clausula vera"
  end

  context "with a raised seventh in Phrygian" do
    let(:flow) { flow_for(upper: "c4|^d4|e4|]", lower: "A,4|F4|E4|]", key: "Ephr") }

    it "marks the cadence" do
      expect(assessments(flow).first).not_to be_adherent
    end
  end

  context "with a raised second degree in Phrygian, both voices stepping a whole step" do
    let(:flow) { flow_for(upper: "a4|^f4|e4|]", lower: "A,4|D4|E4|]", key: "Ephr") }

    it "marks the cadence in both voices" do
      expect(assessments(flow).map(&:adherent?)).to eq [false, false]
    end

    it "names the minor third or major sixth" do
      expect(assessments(flow).first.message).to include("a minor third or major sixth apart")
    end
  end

  context "with the voices a minor tenth apart before the final" do
    let(:flow) { flow_for(upper: "a4|e'4|d'4|]", lower: "A,4|^C4|D4|]") }

    it_behaves_like "a clausula vera"
  end

  context "with a minor key" do
    let(:flow) { flow_for(upper: "c4|^c4|d4|]", lower: "F4|E4|D4|]", key: "Dm") }

    it_behaves_like "a clausula vera"
  end

  context "with a major key, where the seventh is already a half step below" do
    let(:flow) { flow_for(upper: "e4|B4|c4|]", lower: "C4|D4|C4|]", key: "C") }

    it_behaves_like "a clausula vera"
  end

  context "with both voices stepping the same way into the final" do
    let(:flow) { flow_for(upper: "f4|e4|d4|]", lower: "D4|E4|D4|]") }

    it "marks the cadence with the clausula vera message" do
      expect(assessments(flow).first.message).to include("Close with the clausula vera")
    end
  end

  context "with the authentic cadence's 5 to 1 in the lower voice" do
    let(:flow) { flow_for(upper: "f4|^c4|d4|]", lower: "D4|A,4|D,4|]") }

    it "marks the cadence" do
      expect(assessments(flow).map(&:adherent?)).to eq [false, false]
    end
  end

  context "with a final fifth instead of an octave" do
    let(:flow) { flow_for(upper: "f4|e4|a4|]", lower: "A,4|^C4|D4|]") }

    it "marks the cadence" do
      expect(assessments(flow).first).not_to be_adherent
    end
  end

  it "is judged for the pair of voices" do
    expect(described_class.scope).to eq :texture
  end

  describe "the mark" do
    def marked(voice)
      assess(described_class, voice).marks.map { |mark| [mark.code, mark.voice_events.to_set] }
    end

    def closing_notes(flow)
      flow.voices.flat_map { |voice| voice.notes.last(2) }.to_set
    end

    context "with both voices stepping the same way into the final" do
      let(:flow) { flow_for(upper: "f4|e4|d4|]", lower: "D4|E4|D4|]") }

      it "covers the last two notes of both voices" do
        expect(marked(flow.voices.first)).to eq [["2:1:000 to 4:1:000", closing_notes(flow)]]
      end

      it "is the same from the lower voice" do
        expect(marked(flow.voices.last)).to eq marked(flow.voices.first)
      end

      it "names the same fault from either voice" do
        expect(assessments(flow).map(&:message).uniq.length).to eq 1
      end
    end

    context "with an unraised seventh" do
      let(:flow) { flow_for(upper: "a4|c4|d4|]", lower: "F4|E4|D4|]") }

      it "asks for the raise from either voice" do
        expect(assessments(flow).map(&:violation_key)).to eq [described_class::UNRAISED_VIOLATION_KEY] * 2
      end
    end

    context "with a rest after the lower voice's final" do
      let(:flow) { flow_for(upper: "a4|^c4|d4|]", lower: "F4|E4|D4|z4|]") }

      it "keeps the cadence" do
        expect(assessments(flow)).to all(be_adherent)
      end
    end

    context "with the upper voice ending after the lower" do
      let(:flow) { flow_for(upper: "a4|^c4|d4|d4|]", lower: "F4|E4|D4|]") }

      it "spans from the earlier voice's approach to the later voice's end" do
        expect(marked(flow.voices.last)).to eq [["2:1:000 to 5:1:000", closing_notes(flow)]]
      end
    end

    context "with a rest before the final" do
      let(:flow) { flow_for(upper: "a4|^c2 z2|d4|]", lower: "F4|E4|D4|]") }

      it "keeps the cadence, the approaches still sounding together" do
        expect(assessments(flow)).to all(be_adherent)
      end
    end

    context "with the final tied over" do
      let(:flow) { flow_for(upper: "a4|^c4|d4-|d4|]", lower: "F4|E4|D4-|D4|]") }

      it "reads the tied final as one note" do
        expect(assessments(flow)).to all(be_adherent)
      end
    end
  end

  context "with a silent companion" do
    let(:flow) { flow_for(upper: "f4|e4|d4|]", lower: "z4|z4|z4|]") }

    it "marks neither voice" do
      expect(assessments(flow).map(&:marks)).to eq [[], []]
    end
  end

  context "with no other voice" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:Ddor\nf4|e4|d4|]\n") }

    it "marks nothing" do
      expect(assess(described_class, flow.voices.first)).to be_adherent
    end
  end

  describe ".with" do
    it "defaults to the clausula vera" do
      expect(described_class.with.config).to eq(forms: [:clausula_vera])
    end

    it "names a form it does not have, and where the authentic cadence is" do
      expect { described_class.with(forms: [:authentic]) }
        .to raise_error(ArgumentError, "ClausulaVera has no authentic form (supported: clausula_vera); the authentic cadence is AuthenticCadence")
    end
  end
end
