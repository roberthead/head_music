require "spec_helper"

describe HeadMusic::Style::Guides::FreeSpeciesHarmony do
  let(:guidelines) { HeadMusic::Style::Guidelines }

  def tier(guide, name)
    guide.items_by_tier[name].map(&:guideline)
  end

  def flow_for(upper, lower)
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/4
      K:Ddor
      V:upper
      #{upper}
      V:lower
      #{lower}
    ABC
  end

  def marked_guidelines(guide, voice)
    guide.assess(voice).guide_item_assessments.reject(&:adherent?).map(&:guideline)
  end

  def item_of(guide, guideline)
    guide.guide_items.detect { |item| item.guideline == guideline }
  end

  describe "tiers" do
    it "teaches free dissonance treatment, the clausula vera, and independent textures" do
      expect(tier(described_class, :primary))
        .to eq [guidelines::FreeDissonanceTreatment, guidelines::ClausulaVera, guidelines::IndependentTextures]
    end

    it "keeps the inherited two-part craft and the preferences about the two figures as background" do
      figure_preferences = [guidelines::BeginCambiataOnDownbeat, guidelines::ContinueAfterDoubleNeighbor]

      expect(tier(described_class, :secondary))
        .to contain_exactly(*described_class::INHERITED_HARMONIC_CRAFT, *figure_preferences)
    end

    it "adds BarCount to the background only when a length is configured" do
      expect(guidelines_of(described_class)).not_to include(guidelines::BarCount)
      expect(tier(described_class.with(bars: 8..12), :secondary)).to include(guidelines::BarCount)
    end

    it "reads an Integer number of bars as an exact count" do
      bar_count = described_class.with(bars: 8).items_by_tier[:secondary].detect { |item| item.guideline == guidelines::BarCount }
      expect(bar_count.config).to eq(bars: 8..8)
    end

    it "leaves the primary tier alone when a length is configured" do
      expect(described_class.with(bars: 8..).items_by_tier[:primary]).to eq described_class.items_by_tier[:primary]
    end
  end

  describe "configured with imitation: and sequence:" do
    let(:both) { described_class.with(imitation: {}, sequence: {}) }

    it "teaches the imitative opening and the sequence beside its own rules" do
      expect(tier(both, :primary))
        .to eq [*tier(described_class, :primary), guidelines::ImitativeOpening, guidelines::SequentialPassage]
    end

    it "adds the limit on a sequence's length to the background, before BarCount" do
      expect(tier(both, :secondary)).to eq [*tier(described_class, :secondary), guidelines::AvoidOverlongSequences]
      expect(tier(both.with(bars: 8), :secondary).last).to eq guidelines::BarCount
    end

    it "has the items it has unconfigured when neither is asked for" do
      expect(described_class.with(imitation: nil, sequence: nil).items_by_tier).to eq described_class.items_by_tier
    end

    it "passes each Hash's settings to its guideline, and the limit to the background" do
      configured = described_class.with(imitation: {offset: 1}, sequence: {statements: 4, limit: 5})
      configs = [guidelines::ImitativeOpening, guidelines::SequentialPassage, guidelines::AvoidOverlongSequences]
        .map { |guideline| item_of(configured, guideline).config }

      expect(configs).to match [include(offset: 1), include(statements: 4), {limit: 5}]
    end

    it "is the same guide whether a Hash's keys are Strings or Symbols" do
      from_strings = described_class.with(imitation: {"offset" => 1}, sequence: {"statements" => 4})

      expect(from_strings).to eq described_class.with(imitation: {offset: 1}, sequence: {statements: 4})
    end

    it "refuses a setting the guideline does not take, one under the other Hash, and a value that is not a Hash" do
      expect { described_class.with(sequence: {length: 3}) }.to raise_error(ArgumentError, /sequence: takes .* not length/)
      expect { described_class.with(imitation: {direction: :ascending}) }.to raise_error(ArgumentError, /imitation: takes .* not direction/)
      expect { described_class.with(imitation: [:offset, 1]) }.to raise_error(ArgumentError, /imitation: must be a Hash/)
    end

    it "leaves the limit out for limit: nil, and refuses one below the statements asked for" do
      expect(tier(described_class.with(sequence: {limit: nil}), :secondary)).to eq tier(described_class, :secondary)
      expect { described_class.with(sequence: {statements: 4, limit: 3}) }.to raise_error(ArgumentError, /limit of 3 is below the 4 statements/)
    end

    it "is not changed by a Hash the caller changes after configuring" do
      sequence = {transposition: [2]}
      configured = described_class.with(sequence: sequence)
      sequence[:transposition] << 3

      expect(configured).to eq described_class.with(sequence: {transposition: [2]})
    end
  end

  # The answer at the octave in bars 2 and 3, then a model of four notes
  # stated three times, each a step lower, in bars 4 to 6.
  context "with a passage that opens in imitation and holds a sequence" do
    let(:both) { described_class.with(imitation: {}, sequence: {}) }
    let(:flow) { flow_for("d2 a2|f g a g|a2 f2|a f g a|g e f g|f d e f|e2 ^c2|d4|]", "z4|D2 A2|F G A G|F4|E4|D4|G2 E2|D4|]") }

    it "grades both voices perfectly when asked for both" do
      expect(flow.voices.map { |voice| both.assess(voice).fitness }).to eq [1.0, 1.0]
    end

    it "marks the direction alone when the sequence is asked to rise" do
      rising = described_class.with(imitation: {}, sequence: {direction: :ascending})

      expect(flow.voices.map { |voice| marked_guidelines(rising, voice) }).to eq [[guidelines::SequentialPassage]] * 2
    end
  end

  # A Fux fifth-species exercise is valid free species, its cantus firmus a
  # voice that keeps to whole notes.
  context "with Fux's figure 83" do
    let(:flow) { fux_fifth_species_examples.detect { |example| example.source.end_with?("figure 83") }.flow }

    it "grades both voices perfectly" do
      expect(flow.voices.map { |voice| described_class.assess(voice).fitness }).to eq [1.0, 1.0]
    end
  end

  describe "written faults" do
    context "with an unprepared downbeat dissonance" do
      let(:flow) { flow_for("a4|g4|f2 e2|^c4|d4|]", "D4|A,4|D2 C2|E4|D4|]") }

      it "marks the dissonance, as both dissonance rules see it" do
        expect(marked_guidelines(described_class, flow.voices.first))
          .to contain_exactly(guidelines::FreeDissonanceTreatment, guidelines::ConsonantDownbeats)
      end
    end

    context "with parallel fifths from beat to beat" do
      let(:flow) { flow_for("a4|f g a2|f2 e2|^c4|d4|]", "D4|D C D2|D2 C2|E4|D4|]") }

      it "marks the parallels" do
        expect(marked_guidelines(described_class, flow.voices.first)).to eq [guidelines::NoParallelPerfectWithSyncopation]
      end
    end

    context "with both voices in quarters for three bars" do
      let(:flow) { flow_for("a g f e|f g a b|a g f e|^c4|d4|]", "D E F G|A, B, C D|C B, A, G,|E4|D4|]") }

      it "marks the shared texture" do
        expect(marked_guidelines(described_class, flow.voices.first)).to eq [guidelines::IndependentTextures]
      end
    end

    context "with a cadence in which both voices step the same way" do
      let(:flow) { flow_for("a4|f4|e4|d4|]", "F4|A,4|E4|D4|]") }

      it "marks the cadence" do
        expect(marked_guidelines(described_class, flow.voices.first)).to include(guidelines::ClausulaVera)
      end
    end
  end

  context "with a staggered entry under the whole guide" do
    let(:flow) { flow_for("z2 a2|f2 g a|b2 a2|g f e2|f2 e2|^c4|d4|]", "D4|D2 E2|D2 F2|G2 A2|D4|E4|D4|]") }

    it "marks nothing for the voice entering late" do
      marks = HeadMusic::Style::Guide.get!("free_species").assess(flow.voices.first).guide_item_assessments.flat_map(&:marks)

      expect(marks.map(&:start_position)).to all(be >= HeadMusic::Content::Position.new(flow, "2:1"))
    end
  end

  # How a limit is written must not change what anything else weighs.
  context "with a length limit and a dissonance fault" do
    let(:flow) { flow_for("a4|g4|f2 e2|f2 g2|a2 g2|f2 e2|^c4|d4|]", "D4|A,4|D4|D4|C4|D4|E4|D4|]") }

    it "grades the same under any limit the passage meets" do
      grades = [8.., 8..12, 8].map { |bars| described_class.with(bars: bars).assess(flow.voices.first).fitness }
      expect(grades.uniq.length).to eq 1
      expect(grades.first).to be < 1
    end
  end
end
