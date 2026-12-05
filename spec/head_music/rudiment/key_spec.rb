require "spec_helper"

describe HeadMusic::Rudiment::Key do
  describe ".get" do
    subject { described_class.get(identifier) }

    context "when given 'C major'" do
      let(:identifier) { "C major" }

      it { is_expected.to be_a(described_class) }
      its(:tonic_spelling) { is_expected.to eq "C" }
      its(:quality) { is_expected.to eq :major }
      its(:name) { is_expected.to eq "C major" }
      its(:to_s) { is_expected.to eq "C major" }
      it { is_expected.to be_major }
      it { is_expected.not_to be_minor }
      its(:relative) { is_expected.to eq described_class.get("A minor") }
    end

    context "when given 'A minor'" do
      let(:identifier) { "A minor" }

      it { is_expected.to be_a(described_class) }
      its(:tonic_spelling) { is_expected.to eq "A" }
      its(:quality) { is_expected.to eq :minor }
      its(:name) { is_expected.to eq "A minor" }
      it { is_expected.not_to be_major }
      it { is_expected.to be_minor }
      its(:relative) { is_expected.to eq described_class.get("C major") }
    end

    context "when given 'Eb major'" do
      let(:identifier) { "Eb major" }

      it { is_expected.to be_a(described_class) }
      its(:tonic_spelling) { is_expected.to eq "Eb" }
      its(:quality) { is_expected.to eq :major }
      its(:name) { is_expected.to eq "E♭ major" }
      it { is_expected.to be_major }
      it { is_expected.not_to be_minor }
      its(:relative) { is_expected.to eq described_class.get("C minor") }
    end

    context "when given just a tonic" do
      let(:identifier) { "G" }

      its(:quality) { is_expected.to eq :major }
      its(:name) { is_expected.to eq "G major" }
    end

    context "when given an instance" do
      let(:instance) { described_class.get("D major") }
      let(:identifier) { instance }

      it "returns that instance" do
        expect(described_class.get(identifier)).to be instance
      end
    end
  end

  describe ".new" do
    context "when given an invalid quality" do
      it "raises an ArgumentError" do
        expect { described_class.new("C", :diminished) }.to raise_error(ArgumentError, /major or :minor/)
      end
    end
  end

  describe "#scale" do
    subject(:key) { described_class.get("C major") }

    it "returns the appropriate scale" do
      expect(key.scale).to be_a(HeadMusic::Rudiment::Scale)
      expect(key.scale.spellings.map(&:to_s)).to eq %w[C D E F G A B C]
    end
  end

  describe "#key_signature" do
    subject(:key) { described_class.get("D major") }

    it "returns the appropriate key signature" do
      expect(key.key_signature).to be_a(HeadMusic::Rudiment::KeySignature)
      expect(key.key_signature.sharps.map(&:to_s)).to eq %w[F♯ C♯]
    end
  end

  describe "#relative" do
    context "for a major key" do
      subject(:major_key) { described_class.get("C major") }

      it "returns the relative minor key" do
        expect(major_key.relative).to be_a(described_class)
        expect(major_key.relative.name).to eq "A minor"
      end
    end

    context "for a minor key" do
      subject(:minor_key) { described_class.get("A minor") }

      it "returns the relative major key" do
        expect(minor_key.relative).to be_a(described_class)
        expect(minor_key.relative.name).to eq "C major"
      end
    end

    {
      "E♭ minor" => "G♭ major",
      "B♭ minor" => "D♭ major",
      "A♭ minor" => "C♭ major",
      "D♯ minor" => "F♯ major",
      "G♯ minor" => "B major"
    }.each do |minor_name, major_name|
      it "pairs #{minor_name} with #{major_name}" do
        expect(described_class.get(minor_name).relative.name).to eq major_name
        expect(described_class.get(major_name).relative.name).to eq minor_name
      end
    end
  end

  describe "#leading_tone_spelling" do
    it "is the seventh degree of a major key" do
      expect(described_class.get("E♭ major").leading_tone_spelling).to eq "D"
    end

    it "is the raised seventh degree of a sharp minor key" do
      expect(described_class.get("G♯ minor").leading_tone_spelling).to eq "F𝄪"
    end

    it "is the raised seventh degree of a flat minor key" do
      expect(described_class.get("F minor").leading_tone_spelling).to eq "E"
    end
  end

  describe "#parallel" do
    context "for a major key" do
      subject(:major_key) { described_class.get("C major") }

      it "returns the parallel minor key" do
        expect(major_key.parallel).to be_a(described_class)
        expect(major_key.parallel.name).to eq "C minor"
      end
    end

    context "for a minor key" do
      subject(:minor_key) { described_class.get("C minor") }

      it "returns the parallel major key" do
        expect(minor_key.parallel).to be_a(described_class)
        expect(minor_key.parallel.name).to eq "C major"
      end
    end
  end

  describe "#==" do
    let(:first_c_major) { described_class.get("C major") }
    let(:second_c_major) { described_class.get("C major") }
    let(:c_minor) { described_class.get("C minor") }
    let(:d_major) { described_class.get("D major") }

    it "considers identical keys equal" do
      expect(first_c_major).to eq second_c_major
    end

    it "considers different keys unequal" do
      expect(first_c_major).not_to eq c_minor
      expect(first_c_major).not_to eq d_major
    end
  end

  describe ".for_fifths" do
    it "reads a signature of no accidentals as C major" do
      expect(described_class.for_fifths(0).name).to eq "C major"
    end

    it "reads sharps as the major key with that many" do
      expect((1..7).map { |n| described_class.for_fifths(n).name })
        .to eq ["G major", "D major", "A major", "E major", "B major", "F♯ major", "C♯ major"]
    end

    it "reads flats as the major key with that many" do
      expect((-7..-1).map { |n| described_class.for_fifths(n).name })
        .to eq ["C♭ major", "G♭ major", "D♭ major", "A♭ major", "E♭ major", "B♭ major", "F major"]
    end

    # Signatures themselves run past seven -- G♯ major counts each double sharp
    # twice and reaches eight -- but no conventional major key names one.
    it "has no reading for a theoretical signature" do
      expect { described_class.for_fifths(8) }
        .to raise_error ArgumentError, /no conventional key for a signature of 8 fifths/
    end
  end

  describe ".for_signature" do
    def key_for(name)
      described_class.for_signature(HeadMusic::Rudiment::KeySignature.get(name)).name
    end

    it "reads a major or minor signature as its own key" do
      expect([key_for("E♭ major"), key_for("F♯ minor")]).to eq ["E♭ major", "F♯ minor"]
    end

    it "reads a mode as the major or minor key on its tonic, by its third" do
      expect([key_for("D dorian"), key_for("G mixolydian")]).to eq ["D minor", "G major"]
    end
  end
end
