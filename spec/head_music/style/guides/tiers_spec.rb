require "spec_helper"

describe HeadMusic::Style::Guides::Tiers do
  let(:guidelines) { HeadMusic::Style::Guidelines }
  let(:three_notes) { guidelines::MinimumNotes.with(3) }

  describe ".resolve" do
    subject(:resolved) do
      described_class.resolve("Lesson", gate: [three_notes, nil], primary: guidelines::EndOnTonic)
    end

    it "answers every tier, in grading order" do
      expect(resolved.keys).to eq %i[gate primary secondary]
    end

    it "wraps a bare guideline as an item" do
      expect(resolved[:primary]).to eq [HeadMusic::Style::GuideItem.wrap(guidelines::EndOnTonic)]
    end

    it "drops a nil entry, so a guide may name an optional item inline" do
      expect(resolved[:gate]).to eq [three_notes]
    end

    it "answers an empty list for a tier left undeclared" do
      expect(resolved[:secondary]).to eq []
    end

    it "freezes the tiers and their lists" do
      expect([resolved, *resolved.values]).to all(be_frozen)
    end

    it "names the guide when it refuses the tiers" do
      expect { described_class.resolve("Lesson", gate: [three_notes]) }.to raise_error(
        ArgumentError, /Lesson declares no primary guide items/
      )
    end
  end

  describe ".wrap" do
    it "leaves out the entries of an excluded guideline, whatever their setting" do
      wrapped = described_class.wrap([three_notes, guidelines::EndOnTonic], guidelines::MinimumNotes)

      expect(wrapped.map(&:guideline)).to eq [guidelines::EndOnTonic]
    end
  end
end
