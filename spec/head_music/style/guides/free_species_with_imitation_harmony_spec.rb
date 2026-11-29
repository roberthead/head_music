require "spec_helper"

describe HeadMusic::Style::Guides::FreeSpeciesWithImitationHarmony do
  let(:guidelines) { HeadMusic::Style::Guidelines }
  let(:free_species_harmony) { HeadMusic::Style::Guides::FreeSpeciesHarmony }
  let(:upper_line) { "d2 a2|f g a g|a2 f2|c2 d2|^c4|d4|]" }
  let(:imitative) { flow_for(upper_line, "z4|D2 A2|F G A G|A2 F2|E4|D4|]") }
  let(:rewritten) { flow_for(upper_line, "z4|D2 F2|D E F G|A2 F2|E4|D4|]") }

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

  def imitative_opening_of(guide)
    guide.items_by_tier[:primary].detect { |item| item.guideline == guidelines::ImitativeOpening }
  end

  describe "tiers" do
    it "teaches the imitative opening beside what free species harmony teaches" do
      expect(tier(described_class, :primary)).to eq [*tier(free_species_harmony, :primary), guidelines::ImitativeOpening]
    end

    it "keeps the gates and the background of free species harmony" do
      expect(described_class.items_by_tier.slice(:gate, :secondary)).to eq free_species_harmony.items_by_tier.slice(:gate, :secondary)
    end

    it "adds BarCount to the background only when a length is configured" do
      expect(guidelines_of(described_class)).not_to include(guidelines::BarCount)
      expect(tier(described_class.with(bars: 8..12), :secondary)).to include(guidelines::BarCount)
    end

    it "asks by default for any delay and kind at the unison, octave, fifth, or fourth, unchanged" do
      expect(imitative_opening_of(described_class).config).to eq(offset: nil, kind: nil, transposition: [1, 4, 5, 8], changes: [])
    end

    it "passes its settings to the guideline" do
      configured = described_class.with(offset: "whole", kind: :free, transposition: nil, changes: [:inversion])
      expect(imitative_opening_of(configured).config)
        .to eq(offset: HeadMusic::Rudiment::RhythmicDuration.get("whole"), kind: :free, transposition: nil, changes: [:inversion])
    end

    it "refuses a setting the guideline cannot read" do
      expect { described_class.with(transposition: :fifth) }.to raise_error(ArgumentError, /transposition:/)
    end

    it "is registered under its own key" do
      expect(HeadMusic::Style::Guide.get("free_species_with_imitation_harmony")).to be described_class
    end
  end

  context "with a passage that opens in imitation" do
    it "grades both voices perfectly" do
      expect(imitative.voices.map { |voice| described_class.assess(voice).fitness }).to eq [1.0, 1.0]
    end

    it "grades the opening against the delay asked for" do
      grades = [1, 2].map { |bars| described_class.with(offset: bars).assess(imitative.voices.first).fitness }
      expect(grades.first).to eq 1.0
      expect(grades.last).to be < 1
    end

    it "grades a real imitation lower when a tonal answer is asked for" do
      expect(described_class.with(kind: :tonal).assess(imitative.voices.first).fitness).to be < 1
    end

    it "grades the octave lower when the fifth is asked for" do
      expect(described_class.with(transposition: :perfect_fifth).assess(imitative.voices.first).fitness).to be < 1
    end
  end

  context "with the same passage and the answer rewritten" do
    it "marks the opening in both voices, and nothing else" do
      expect(rewritten.voices.map { |voice| marked_guidelines(described_class, voice) }).to eq [[guidelines::ImitativeOpening]] * 2
    end

    it "grades both voices lower than the imitative passage" do
      expect(rewritten.voices.map { |voice| described_class.assess(voice).fitness }).to all(be_between(0.5, 0.99))
    end

    it "is perfect free species harmony all the same" do
      expect(rewritten.voices.map { |voice| free_species_harmony.assess(voice).fitness }).to eq [1.0, 1.0]
    end
  end

  # A cantus firmus exercise opens together and imitates nothing, so the
  # opening is the one thing the guide finds missing.
  context "with Fux's figure 83" do
    let(:flow) { fux_fifth_species_examples.detect { |example| example.source.end_with?("figure 83") }.flow }

    it "marks only the opening" do
      expect(flow.voices.map { |voice| marked_guidelines(described_class, voice) }).to eq [[guidelines::ImitativeOpening]] * 2
    end
  end

  describe "the composite" do
    let(:composite) { HeadMusic::Style::Guide.get!("free_species_with_imitation") }
    let(:free_species) { HeadMusic::Style::Guide.get!("free_species") }

    it "grades the imitative passage as free species does" do
      voice = imitative.voices.last
      expect(composite.assess(voice).fitness).to eq free_species.assess(voice).fitness
    end

    it "grades the rewritten passage lower than free species does" do
      voice = rewritten.voices.last
      expect(composite.assess(voice).fitness).to be < free_species.assess(voice).fitness
    end
  end
end
