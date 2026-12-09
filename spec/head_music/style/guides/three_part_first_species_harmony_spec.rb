require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guides::ThreePartFirstSpeciesHarmony do
  guidelines = HeadMusic::Style::Guidelines

  def guidelines_in(tier)
    described_class.items_by_tier[tier].map(&:guideline)
  end

  def item_for(guideline)
    described_class.guide_items.detect { |item| item.guideline == guideline }
  end

  it "is a harmony guide" do
    expect(described_class.category).to eq :harmony
  end

  it "is registered under its key" do
    expect(HeadMusic::Style::Guide.get("three_part_first_species_harmony")).to eq described_class
  end

  it "asks for three voices before it judges anything" do
    expect(guidelines_in(:gate)).to eq [guidelines::SetAgainstAnotherVoice, guidelines::MinimumNotes, guidelines::VoiceCount]
  end

  it "teaches the chord: its consonance, its ends, its cadence, its doublings, and its spacing (pp. 26-34)" do
    expect(guidelines_in(:primary).map { |guideline| guideline.name.split("::").last }).to eq %w[
      ConsonantChords FrameWithTonicChords LeadingToneCadence AvoidTripledTones AvoidOpenFifthChords
      LimitConsecutiveIncompleteChords LimitOuterVoiceSpacing KeepUpperVoicesWithinOctave AvoidCrossRelations
      NoUnisonsInMiddle AvoidDoubledLeadingTone
    ]
  end

  it "holds the motion of the voices as craft (pp. 31-32)" do
    expect(guidelines_in(:secondary)).to eq [
      guidelines::NoParallelPerfectOnDownbeats, guidelines::LimitSimilarMotionToPerfection,
      guidelines::PreferImperfectOuterIntervals, guidelines::LimitParallelImperfectConsonances,
      guidelines::AvoidCrossingVoices, guidelines::AvoidOverlappingVoices
    ]
  end

  it "holds none of the rules that measure every pair of voices alike" do
    expect(described_class.guide_items.map(&:guideline)).not_to include(
      guidelines::ConsonantDownbeats, guidelines::ApproachPerfectionContrarily, guidelines::PreferImperfect,
      guidelines::PreferContraryMotion, guidelines::OneToOne
    )
  end

  it "forbids every doubling of the leading tone (p. 30)" do
    expect(item_for(guidelines::AvoidDoubledLeadingTone).config).to eq(passing: false)
  end

  it "allows two incomplete chords in a row (p. 28) and three parallel thirds or sixths (p. 32)" do
    configs = [guidelines::LimitConsecutiveIncompleteChords, guidelines::LimitParallelImperfectConsonances]
      .map { |guideline| item_for(guideline).config }

    expect(configs).to eq [{maximum: 2}, {maximum: 3}]
  end

  it "does not grade two voices" do
    flow = chord_flow("e|d|e|d|c|]", "C|B,|C|B,|C|]")
    expect(described_class.assess_flow(flow, voices: flow.voices)).not_to be_assessable
  end

  it "grades three" do
    flow = salzer_schachter_three_part_example("1-83")
    expect(described_class.assess_flow(flow)).to be_assessable
  end

  it "draws no mark on Example 1-83" do
    flow = salzer_schachter_three_part_example("1-83")
    expect(described_class.assess_flow(flow).fitness).to eq 1
  end
end
