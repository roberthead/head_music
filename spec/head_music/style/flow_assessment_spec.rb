require "spec_helper"

describe HeadMusic::Style::FlowAssessment do
  subject(:assessment) { guide.assess_flow(flow) }

  # Parallel octaves and fifths on the downbeats, a direct fifth, and more
  # perfect consonances than imperfect: every fault lies between the voices.
  let(:parallel_flow) do
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/1
      K:C
      V:1
      c | d | e | d | c |]
      V:2
      C | G | A | G | C |]
    ABC
  end

  # The upper voice leaps to and from D5 in bar 2 and ends off the tonic; the
  # lower leaps to and from B3 in bar 4. Each dissonance is its own voice's.
  let(:leaping_flow) do
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/4
      K:C
      V:1
      e4 | g2 d2 | g4 | c4 | d4 | e4 |]
      V:2
      C4 | E4 | B,4 | E2 B,2 | G,4 | C4 |]
    ABC
  end

  let(:three_voice_flow) do
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/4
      K:C
      V:1
      e4 | g2 d2 | g4 | c4 | d4 | e4 |]
      V:2
      G4 | c4 | B4 | G4 | G4 | G4 |]
      V:3
      C4 | E4 | B,4 | E2 B,2 | G,4 | C4 |]
    ABC
  end

  # The lower voice has two notes, too few to be assessed.
  let(:short_flow) do
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/4
      K:C
      V:1
      e4 | g2 d2 | g4 | c4 | d4 | e4 |]
      V:2
      C4 | G,4 |]
    ABC
  end

  let(:counterpoint) { HeadMusic::Style::Guide.get!("eighteenth_century_counterpoint") }
  let(:melody) { HeadMusic::Style::Guides::EighteenthCenturyMelody }
  let(:harmony) { HeadMusic::Style::Guides::EighteenthCenturyHarmony }

  def geometric_mean(values)
    values.reduce(:*)**(1.0 / values.length)
  end

  def item_for(assessment, guideline)
    assessment.guide_item_assessments.detect { |item| item.guideline == guideline }
  end

  def marked(item_assessment)
    item_assessment.marks.map { |mark| [mark.code, mark.voice_events] }
  end

  describe "the assessment protocol" do
    context "with a harmony guide" do
      let(:guide) { harmony }
      let(:flow) { parallel_flow }
      let(:voices) { flow.voices }

      it_behaves_like "a style assessment", flow_level: true
    end

    context "with a composite guide" do
      let(:guide) { counterpoint }
      let(:flow) { leaping_flow }
      let(:voices) { flow.voices }

      it_behaves_like "a style assessment", flow_level: true
    end

    context "with a melody guide and one written voice" do
      let(:guide) { melody }
      let(:flow) { parallel_flow }
      let(:voices) { [flow.voices.first] }

      it_behaves_like "a style assessment", flow_level: true, adherent: true
    end

    context "with a written voice too short to assess" do
      let(:guide) { counterpoint }
      let(:flow) { short_flow }
      let(:voices) { flow.voices }

      it_behaves_like "a style assessment", flow_level: true, assessable: false
    end

    it "declares the same public instance methods as a leaf assessment" do
      expect(described_class.public_instance_methods(false))
        .to match_array HeadMusic::Style::GuideAssessment.public_instance_methods(false)
    end
  end

  describe "a fault of the texture" do
    let(:flow) { parallel_flow }

    context "with the eighteenth-century harmony guide" do
      let(:guide) { harmony }

      it "is reported once, as it is when either voice is graded alone" do
        faults = assessment.guide_item_assessments.reject(&:adherent?)

        expect(faults.to_h { |item| [item.guideline.name.split("::").last, item.marks.length] }).to eq(
          "NoParallelPerfectOnDownbeats" => 2, "PreferImperfect" => 1, "AvoidDirectPerfectConsonances" => 1
        )
      end

      it "grades the texture as either voice was graded alone" do
        expect(flow.voices.map { |voice| guide.assess(voice).fitness }).to all(eq assessment.fitness)
        expect(assessment.fitness).to be_within(1e-12).of(0.915118664167)
      end
    end

    context "with the free species harmony guide" do
      let(:guide) { HeadMusic::Style::Guides::FreeSpeciesHarmony }

      it "is reported once for every texture item" do
        texture_items = guide.guide_items.select { |item| item.guideline.texture? }
        per_voice = guide.assess(flow.voices.first)

        texture_items.each do |item|
          expect(marked(item_for(assessment, item.guideline))).to eq marked(item_for(per_voice, item.guideline))
        end
      end
    end
  end

  describe "a fault of a voice" do
    let(:guide) { HeadMusic::Style::Guides::FreeSpeciesHarmony }
    let(:flow) { leaping_flow }
    let(:guideline) { HeadMusic::Style::Guidelines::FreeDissonanceTreatment }
    let(:per_voice) { flow.voices.map { |voice| item_for(guide.assess(voice), guideline) } }

    it "is assessed in each written voice, its marks pooled into one harmony item" do
      expect(per_voice.map { |item| item.marks.length }).to eq [1, 1]
      expect(marked(item_for(assessment, guideline))).to eq per_voice.flat_map { |item| marked(item) }
    end

    it "scores the pooled item as the product of the voices' fitness" do
      expect(item_for(assessment, guideline).fitness).to eq per_voice.map(&:fitness).reduce(:*)
    end
  end

  describe "#fitness" do
    let(:guide) { counterpoint }

    def melody_and_harmony(flow)
      [geometric_mean(flow.voices.map { |voice| melody.assess(voice).fitness }), harmony.assess_flow(flow).fitness]
    end

    context "with two written voices" do
      let(:flow) { leaping_flow }

      it "is half melody and half harmony" do
        expect(assessment.fitness).to be_within(1e-12).of(geometric_mean(melody_and_harmony(flow)))
      end

      it "reports the melody and harmony halves by category" do
        expect(assessment.fitness_by_category.values_at(:melody, :harmony))
          .to match(melody_and_harmony(flow).map { |half| be_within(1e-12).of(half) })
      end

      it "rests on two melodies that grade differently" do
        expect(melody.assess(flow.voices.first).fitness).to be < melody.assess(flow.voices.last).fitness
      end
    end

    context "with three written voices" do
      let(:flow) { three_voice_flow }

      it "is still half melody and half harmony" do
        expect(assessment.fitness).to be_within(1e-12).of(geometric_mean(melody_and_harmony(flow)))
      end
    end

    context "when one written voice fails a gate" do
      let(:flow) { short_flow }
      let(:gate) { HeadMusic::Style::Guidelines::MinimumNotes }

      it "is not assessable" do
        expect(assessment).not_to be_assessable
      end

      it "stops the harmony at its gates" do
        expect(assessment.assessments.last.guide_item_assessments).to all(be_gate)
      end

      it "multiplies the gate over the written voices" do
        harmony_gate = item_for(assessment.assessments.last, gate)

        expect(harmony_gate.fitness).to eq flow.voices.map { |voice| item_for(harmony.assess(voice), gate).fitness }.reduce(:*)
      end

      it "grades on the gate factors, leaving out a melody that was assessed" do
        melody_gates = flow.voices.map { |voice| melody.assess(voice).gate_factor }

        expect(assessment.fitness).to be_within(1e-12)
          .of(geometric_mean([geometric_mean(melody_gates), assessment.assessments.last.gate_factor]))
        expect(melody.assess(flow.voices.first).fitness).to be < 1
      end

      it "reports the gate factors by category" do
        expect(assessment.fitness_by_category.values).to eq(assessment.fitness_by_category.keys.map { |category|
          geometric_mean(assessment.assessments.select { |member| member.guide.category == category }.map(&:gate_factor))
        })
      end
    end
  end

  describe "the written voices" do
    let(:guide) { counterpoint }
    let(:example) { fux_first_species_examples[7] }

    it "are every voice but a cantus firmus" do
      expect(guide.assess_flow(example.flow).voices).to eq [example.counterpoint_voice]
    end

    it "are the voices named, in the order of the flow" do
      expect(guide.assess_flow(three_voice_flow, voices: three_voice_flow.voices.values_at(2, 0)).voices)
        .to eq three_voice_flow.voices.values_at(0, 2)
    end

    it "grades a named voice's melody and no other" do
      named = guide.assess_flow(parallel_flow, voices: [parallel_flow.voices.last])

      expect(named.assessments.map(&:voices)).to eq [[parallel_flow.voices.last]] * 2
    end

    it "refuses a voice that is not in the flow" do
      expect { guide.assess_flow(parallel_flow, voices: [leaping_flow.voices.first]) }
        .to raise_error(ArgumentError, /not in the flow/)
    end

    it "refuses an empty set of written voices" do
      expect { guide.assess_flow(parallel_flow, voices: []) }.to raise_error(ArgumentError, /at least one written voice/)
    end
  end

  describe "against a cantus firmus" do
    let(:example) { fux_first_species_examples[7] }
    let(:guide) { HeadMusic::Style::Guide.get!("first_species_harmony") }
    let(:per_voice) { guide.assess(example.counterpoint_voice) }

    def graded(assessment)
      assessment.guide_item_assessments.map { |item| [item.guide_item, item.fitness, marked(item)] }
    end

    it "assesses the harmony as the per-voice assessment of the counterpoint does" do
      flow_level = guide.assess_flow(example.flow)

      expect(graded(flow_level)).to eq graded(per_voice)
      expect(flow_level.fitness).to eq per_voice.fitness
    end

    it "is a flow with faults" do
      expect(per_voice.fitness).to be < 1
    end
  end
end
