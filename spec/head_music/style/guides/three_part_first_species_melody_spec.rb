require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guides::ThreePartFirstSpeciesMelody do
  guidelines = HeadMusic::Style::Guidelines

  def guidelines_in(tier)
    described_class.items_by_tier[tier].map(&:guideline)
  end

  def voice_of(label, role)
    salzer_schachter_three_part_example(label).voices.detect { |voice| voice.role.to_s == role }
  end

  def marked_guidelines(label, role)
    described_class.assess(voice_of(label, role)).guide_item_assessments.reject(&:adherent?)
      .map { |assessment| assessment.guide_item.guideline.name.split("::").last }
  end

  it "is a melody guide" do
    expect(described_class.category).to eq :melody
  end

  it "is registered under its key" do
    expect(HeadMusic::Style::Guide.get("three_part_first_species_melody")).to eq described_class
  end

  it "teaches one note to a bar, ties allowed and limited (p. 19)" do
    expect(guidelines_in(:primary)).to eq [guidelines::OnePerBarWithTies, guidelines::LimitTies]
  end

  it "limits the ties to two" do
    expect(described_class.items_by_tier[:primary].last.config).to eq(maximum: 2)
  end

  it "leaves the rhythm rules a tie would break to the rule that admits one" do
    expect(described_class.guide_items.map(&:guideline))
      .not_to include(guidelines::OnePerBar, guidelines::FirstBarWholeNote, guidelines::NoteFillsFinalBar)
  end

  it "leaves how a voice begins and ends to the chords of the harmony guide (pp. 32-34)" do
    expect(described_class.guide_items.map(&:guideline))
      .not_to include(guidelines::EndOnTonic, guidelines::StartOnPerfectConsonance, guidelines::StepUpToFinalNote)
  end

  it "keeps the rest of the craft a moving species holds" do
    expect(guidelines_in(:secondary)).to contain_exactly(
      guidelines::ConsonantClimax, guidelines::Diatonic, guidelines::FrequentDirectionChanges,
      guidelines::LimitOctaveLeaps, guidelines::MostlyConjunct, guidelines::PrepareOctaveLeaps,
      guidelines::SingableIntervals, guidelines::SingableRange, guidelines::StepOutOfUnison
    )
  end

  it "allows every sixth, rising and falling (p. 4)" do
    singable = described_class.guide_items.detect { |item| item.guideline == guidelines::SingableIntervals }
    expect(singable.config.values).to all(include("m6", "M6"))
  end

  it "accepts an upper voice that begins on the third and ends on the fifth (Example 1-83)" do
    expect(marked_guidelines("1-83", "top")).to eq %w[FrequentDirectionChanges]
  end

  it "accepts a bass that leaps to its final (Example 1-84a)" do
    expect(marked_guidelines("1-84a", "bottom")).to be_empty
  end

  it "accepts two ties and a falling minor sixth in one voice (Example 1-84a)" do
    expect(marked_guidelines("1-84a", "top")).to be_empty
  end

  it "marks a third tie (Example 1-82)" do
    expect(marked_guidelines("1-82", "top")).to eq %w[LimitTies]
  end
end
