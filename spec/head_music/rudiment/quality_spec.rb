require "spec_helper"

describe HeadMusic::Rudiment::Quality do
  describe ".get" do
    specify { expect(described_class.get(:major)).not_to be_nil }
    specify { expect(described_class.get(:minor)).not_to be_nil }
    specify { expect(described_class.get(:diminished)).not_to be_nil }
    specify { expect(described_class.get(:augmented)).not_to be_nil }
    specify { expect(described_class.get(:salad)).to be_nil }

    it "reads a two-word name as written or as a key" do
      expect(described_class.get("doubly augmented")).to be described_class.get(:doubly_augmented)
    end

    context "when given an instance" do
      let(:instance) { described_class.get(:diminished) }

      it "returns that instance" do
        expect(described_class.get(instance)).to be instance
      end
    end
  end

  describe ".from" do
    specify { expect(described_class.from(:perfect, 0)).to eq "perfect" }
    specify { expect(described_class.from(:perfect, -1)).to eq "diminished" }
    specify { expect(described_class.from(:major, 0)).to eq "major" }
    specify { expect(described_class.from(:major, -1)).to eq "minor" }

    context "when the starting quality is neither perfect nor major" do
      it "returns nil" do
        expect(described_class.from(:minor, 0)).to be_nil
      end
    end
  end

  describe ".from, past the first alteration" do
    it "names a major interval narrowed past minor" do
      expect((-5..-2).map { |delta| described_class.from(:major, delta) }).to eq [
        "quadruply diminished", "triply diminished", "doubly diminished", "diminished"
      ]
    end

    it "names a perfect interval narrowed or widened" do
      expect([-5, -3, -2, 2, 3, 5].map { |delta| described_class.from(:perfect, delta) }).to eq [
        "quintuply diminished", "triply diminished", "doubly diminished", "doubly augmented", "triply augmented", "quintuply augmented"
      ]
    end

    it "names a major interval widened" do
      expect([1, 2, 4].map { |delta| described_class.from(:major, delta) }).to eq ["augmented", "doubly augmented", "quadruply augmented"]
    end
  end

  describe "a quality past doubly altered" do
    it "is a quality with a shorthand" do
      expect(%w[triply_diminished quintuply_augmented].map { |name| described_class.get(name).shorthand }).to eq %w[ddd AAAAA]
    end

    it "is not found under a word that is no multiple" do
      expect(described_class.get(:triply_major)).to be_nil
    end
  end

  describe "#altered?" do
    it "is false of perfect, major, and minor, and true of the rest" do
      altered = %i[perfect major minor diminished augmented doubly_diminished triply_augmented].map { |name| described_class.get(name).altered? }
      expect(altered).to eq [false, false, false, true, true, true, true]
    end
  end

  describe "equality" do
    specify { expect(described_class.get(:major)).to eq :major }
    specify { expect(described_class.get(:doubly_diminished)).to eq "doubly diminished" }
    specify { expect(described_class.get(:doubly_diminished)).to eq :doubly_diminished }
    specify { expect(described_class.get(:doubly_diminished).to_s).to eq "doubly diminished" }
  end

  describe "predicate_methods" do
    specify { expect(described_class.get(:major)).to be_major }
    specify { expect(described_class.get(:major)).not_to be_minor }
  end
end
