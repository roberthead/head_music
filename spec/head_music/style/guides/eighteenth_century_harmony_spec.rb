require "spec_helper"

describe HeadMusic::Style::Guides::EighteenthCenturyHarmony do
  let(:guidelines) { HeadMusic::Style::Guidelines }
  let(:lower) { "C4|C F G G,|C4|]" }
  let(:resolved) { flow_for("e2 f g|e d c B|c4|]", lower) }
  let(:unresolved) { flow_for("e2 f a|e d c B|c4|]", lower) }

  def tier(guide, name)
    guide.items_by_tier[name].map(&:guideline)
  end

  def flow_for(upper, lower)
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/4
      K:C
      V:upper
      #{upper}
      V:lower
      #{lower}
    ABC
  end

  def marked_guidelines(guide, voice)
    guide.assess(voice).guide_item_assessments.reject(&:adherent?).map(&:guideline)
  end

  it "is a harmony guide" do
    expect(described_class.category).to eq :harmony
  end

  describe "tiers" do
    it "teaches the style's dissonance treatment and the authentic cadence" do
      expect(tier(described_class, :primary))
        .to eq [guidelines::EighteenthCenturyDissonanceTreatment, guidelines::AuthenticCadence]
    end

    it "keeps two preferences about the strong beats as background" do
      expect(tier(described_class, :secondary))
        .to eq [guidelines::NoParallelPerfectOnDownbeats, guidelines::PreferImperfect]
    end

    it "needs another voice and three notes to grade" do
      expect(tier(described_class, :gate)).to eq [guidelines::SetAgainstAnotherVoice, guidelines::MinimumNotes]
      expect(described_class.items_by_tier[:gate].last.config).to eq(minimum: 3)
    end

    it "does not ask for consonant downbeats, nor for the rest of the species' two-part craft" do
      species_only = HeadMusic::Style::Guides::SpeciesHarmony::INHERITED_HARMONIC_CRAFT -
        [guidelines::NoParallelPerfectOnDownbeats, guidelines::PreferImperfect]

      expect(guidelines_of(described_class) & species_only).to be_empty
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

    it "rejects an option it does not take" do
      expect { described_class.with(dotted_rhythms: true) }.to raise_error(ArgumentError, /dotted_rhythms/)
    end
  end

  context "with two voices, neither a cantus firmus, and a dissonance on a strong beat that resolves" do
    it "grades both voices perfectly" do
      expect(resolved.voices.map { |voice| described_class.assess(voice).fitness }).to eq [1.0, 1.0]
    end

    it "grades both perfectly under the composite guide" do
      composite = HeadMusic::Style::Guide.get!("eighteenth_century_counterpoint")

      expect(resolved.voices.map { |voice| composite.assess(voice).fitness }).to eq [1.0, 1.0]
    end
  end

  context "with the same passage and the dissonance left by leap" do
    it "marks the dissonance treatment alone, in the voice that leapt" do
      expect(unresolved.voices.map { |voice| marked_guidelines(described_class, voice) })
        .to eq [[guidelines::EighteenthCenturyDissonanceTreatment], []]
    end

    it "grades lower without ending the grade" do
      fitness = described_class.assess(unresolved.voices.first).fitness

      expect(fitness).to be_between(0.5, 0.99)
    end
  end

  context "with a passage that is too short for the length asked" do
    it "marks the length in the background" do
      expect(marked_guidelines(described_class.with(bars: 8..12), resolved.voices.first)).to eq [guidelines::BarCount]
    end
  end

  context "with a passage that closes without the bass moving from the fifth degree" do
    let(:flow) { flow_for("e2 f g|e d c B|c4|]", "C4|C F E D|C4|]") }

    it "marks the cadence in both voices" do
      expect(flow.voices.map { |voice| marked_guidelines(described_class, voice) })
        .to eq [[guidelines::AuthenticCadence], [guidelines::AuthenticCadence]]
    end
  end
end
