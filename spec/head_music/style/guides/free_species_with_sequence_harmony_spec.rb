require "spec_helper"

describe HeadMusic::Style::Guides::FreeSpeciesWithSequenceHarmony do
  let(:guidelines) { HeadMusic::Style::Guidelines }
  let(:free_species_harmony) { HeadMusic::Style::Guides::FreeSpeciesHarmony }
  let(:lower_line) { "F4|E4|D4|G2 E2|D4|]" }
  let(:sequential) { flow_for("a f g a|g e f g|f d e f|e2 ^c2|d4|]", lower_line) }
  let(:rewritten) { flow_for("a f g a|g2 c'2|b a g f|e2 ^c2|d4|]", lower_line) }
  let(:overlong) { flow_for("d' b c' d'|c' a b c'|b g a b|a f g a|g e f g|f2 d2|e2 ^c2|d4|]", "B4|A4|G4|F4|E4|D4|G2 E2|D4|]") }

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

  def sequential_passage_of(guide)
    guide.items_by_tier[:primary].detect { |item| item.guideline == guidelines::SequentialPassage }
  end

  describe "tiers" do
    it "teaches the sequence beside what free species harmony teaches" do
      expect(tier(described_class, :primary)).to eq [*tier(free_species_harmony, :primary), guidelines::SequentialPassage]
    end

    it "adds the limit on a sequence's length to the background of free species harmony" do
      expect(tier(described_class, :secondary)).to eq [*tier(free_species_harmony, :secondary), guidelines::AvoidOverlongSequences]
    end

    it "lets a sequence run as long as the guide asks, and never shorter than three statements" do
      limits = [2, 3, 5].map do |statements|
        described_class.with(statements: statements).items_by_tier[:secondary].detect { |item| item.guideline == guidelines::AvoidOverlongSequences }.config
      end
      expect(limits).to eq [{limit: 3}, {limit: 3}, {limit: 5}]
    end

    it "keeps the gates of free species harmony" do
      expect(described_class.items_by_tier[:gate]).to eq free_species_harmony.items_by_tier[:gate]
    end

    it "adds BarCount to the background only when a length is configured" do
      expect(guidelines_of(described_class)).not_to include(guidelines::BarCount)
      expect(tier(described_class.with(bars: 8..12), :secondary)).to include(guidelines::BarCount)
    end

    it "asks by default for three statements moving any way" do
      expect(sequential_passage_of(described_class).config).to eq(statements: 3, offset: nil, kind: nil, transposition: nil, direction: nil)
    end

    it "passes its settings to the guideline" do
      configured = described_class.with(statements: 4, offset: "whole", kind: :free, transposition: [2, 3], direction: :descending)
      expect(sequential_passage_of(configured).config).to eq(
        statements: 4, offset: HeadMusic::Rudiment::RhythmicDuration.get("whole"), kind: :free, transposition: [2, 3], direction: :descending
      )
    end

    it "refuses a setting the guideline cannot read" do
      expect { described_class.with(direction: :sideways) }.to raise_error(ArgumentError, /direction:/)
    end

    it "is registered under its own key" do
      expect(HeadMusic::Style::Guide.get("free_species_with_sequence_harmony")).to be described_class
    end
  end

  context "with a passage that holds a sequence" do
    it "grades both voices perfectly" do
      expect(sequential.voices.map { |voice| described_class.assess(voice).fitness }).to eq [1.0, 1.0]
    end

    it "grades the sequence against the direction asked for" do
      grades = %i[descending ascending].map { |direction| described_class.with(direction: direction).assess(sequential.voices.first).fitness }
      expect(grades.first).to eq 1.0
      expect(grades.last).to be < 1
    end

    it "grades three statements lower when four are asked for" do
      expect(described_class.with(statements: 4).assess(sequential.voices.first).fitness).to be < 1
    end
  end

  context "with the same passage and the restatements rewritten" do
    it "marks the missing sequence in both voices, and nothing else" do
      expect(rewritten.voices.map { |voice| marked_guidelines(described_class, voice) }).to eq [[guidelines::SequentialPassage]] * 2
    end

    it "grades both voices lower than the sequential passage" do
      expect(rewritten.voices.map { |voice| described_class.assess(voice).fitness }).to all(be_between(0.5, 0.99))
    end

    it "is perfect free species harmony all the same" do
      expect(rewritten.voices.map { |voice| free_species_harmony.assess(voice).fitness }).to eq [1.0, 1.0]
    end
  end

  context "with a sequence of five statements" do
    it "marks the voice that carries it as overlong, and not the other" do
      marked = overlong.voices.map { |voice| marked_guidelines(described_class, voice).include?(guidelines::AvoidOverlongSequences) }
      expect(marked).to eq [true, false]
    end

    it "meets the sequence asked for all the same" do
      expect(overlong.voices.flat_map { |voice| marked_guidelines(described_class, voice) }).not_to include(guidelines::SequentialPassage)
    end
  end

  describe "the composite" do
    let(:composite) { HeadMusic::Style::Guide.get!("free_species_with_sequence") }
    let(:free_species) { HeadMusic::Style::Guide.get!("free_species") }

    it "grades the sequential passage as free species does" do
      voice = sequential.voices.last
      expect(composite.assess(voice).fitness).to eq free_species.assess(voice).fitness
    end

    it "grades the rewritten passage lower than free species does" do
      voice = rewritten.voices.last
      expect(composite.assess(voice).fitness).to be < free_species.assess(voice).fitness
    end
  end
end
