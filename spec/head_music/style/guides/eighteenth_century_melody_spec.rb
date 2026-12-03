require "spec_helper"

describe HeadMusic::Style::Guides::EighteenthCenturyMelody do
  let(:guidelines) { HeadMusic::Style::Guidelines }

  def tier(name)
    described_class.items_by_tier[name].map(&:guideline)
  end

  def voice_for(line)
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/8\nK:C\n#{line}\n").voices.first
  end

  def marked_guidelines(voice)
    described_class.assess(voice).guide_item_assessments.reject(&:adherent?).map(&:guideline)
  end

  it "is a melody guide" do
    expect(described_class.category).to eq :melody
  end

  it "teaches the eighteenth-century note values" do
    expect(tier(:primary)).to eq [guidelines::AllowEighteenthCenturyRhythmicValues]
  end

  it "asks in the background for an ending on the tonic and for Kennan's melodic craft" do
    expect(tier(:secondary)).to eq [
      guidelines::EndOnTonic, guidelines::AvoidAugmentedSeconds, guidelines::AvoidConsecutiveLargeLeaps,
      guidelines::OutlineChordsWithLeaps
    ]
  end

  it "needs three notes to grade" do
    expect(described_class.items_by_tier[:gate]).to eq [guidelines::MinimumNotes.with(3)]
  end

  it "holds none of the species' melodic core" do
    expect(guidelines_of(described_class) & HeadMusic::Style::Guides::SpeciesMelody::MELODIC_CORE).to be_empty
  end

  it "rejects an option it does not take" do
    expect { described_class.with(bars: 8) }.to raise_error(ArgumentError, /bars/)
  end

  context "with a line in sixteenths that leaps an eleventh and ends on the tonic" do
    let(:voice) { voice_for("c/ d/ e/ f/ g/ e/ c/ g/ c'2 f'2|e'3/ d'/ c'/ g/ e/ g/ c4|]") }

    it "grades perfectly" do
      expect(described_class.assess(voice).fitness).to eq 1.0
    end
  end

  # Two sixths up from C, an augmented second from A flat to B, and two
  # fourths up from E that outline no chord and do not resolve by step.
  context "with a line that holds three faults of melodic craft" do
    let(:voice) { voice_for("c2 a2 f'2 e'2|d'2 c'2 _a2 b2|c'2 e2 a2 d'2|g2 b2 c'4|]") }

    it "faults it for each, and for nothing else" do
      expect(marked_guidelines(voice)).to eq [
        guidelines::AvoidAugmentedSeconds, guidelines::AvoidConsecutiveLargeLeaps, guidelines::OutlineChordsWithLeaps
      ]
    end

    it "grades lower without ending the grade" do
      expect(described_class.assess(voice).fitness).to be_between(0.5, 0.99)
    end
  end

  context "with a sixty-fourth note" do
    let(:voice) { voice_for("c2 d2 e3/ f/8 g/8 a/4 g2|c8|]") }

    it "marks the note values" do
      expect(marked_guidelines(voice)).to eq [guidelines::AllowEighteenthCenturyRhythmicValues]
    end
  end

  context "with a line that ends off the tonic" do
    let(:voice) { voice_for("c2 d2 e2 f2|g8|]") }

    it "marks the ending, which weighs less than the note values" do
      rhythm_fault = described_class.assess(voice_for("c2 d2 e3/ f/8 g/8 a/4 g2|c8|]")).fitness

      expect(marked_guidelines(voice)).to eq [guidelines::EndOnTonic]
      expect(described_class.assess(voice).fitness).to be > rhythm_fault
    end
  end
end
