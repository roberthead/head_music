require "spec_helper"

describe HeadMusic::Style::Guidelines::OneToOne do
  subject(:guideline) { assess(described_class, counterpoint) }

  let(:flow) { HeadMusic::Content::Flow.new(key_signature: "D dorian") }
  let(:counterpoint) { flow.add_voice(role: "counterpoint") }

  context "without another voice" do
    it { is_expected.to be_adherent }
  end

  context "with another voice that has no notes" do
    let!(:silent) { flow.add_voice(role: "cantus firmus") }

    before do
      %w[D5 C5 B4].each.with_index(1) { |pitch, bar| counterpoint.place("#{bar}:1", :whole, pitch) }
    end

    it { is_expected.to be_adherent }

    it "has nothing to compare, whichever voice asks" do
      expect(guideline.marks).to be_empty
      expect(assess(described_class, silent).marks).to be_empty
    end
  end

  context "with another voice" do
    before do
      counterpoint.flow.add_voice(role: "cantus firmus").tap do |cantus|
        %w[D4 F4 E4 D4 G4 F4 A4 G4 F4 E4 D4].each.with_index(1) do |pitch, bar|
          cantus.place("#{bar}:1", :whole, pitch)
        end
      end
    end

    context "with no notes" do
      it "has nothing to compare, as the other voice has nothing when it asks" do
        expect(guideline).to be_adherent
        expect(guideline.marks).to be_empty
        expect(assess(described_class, flow.voices.last).marks).to be_empty
      end
    end

    context "with only one note" do
      before do
        counterpoint.place("1:1", :whole, "D5")
      end

      its(:fitness) { is_expected.to be < HeadMusic::PENALTY_FACTOR }
    end

    context "with a whole note for each whole note in the Cantus" do
      before do
        %w[D5 C5 B4 A4 G4 A4 B4 C5 B4 C5 D5].each.with_index(1) do |pitch, bar|
          counterpoint.place("#{bar}:1", :whole, pitch)
        end
      end

      it { is_expected.to be_adherent }
    end

    context "with an extra note" do
      before do
        %w[D5 C5 B4 A4 G4 A4 B4 C5 A4 B4 C5 D5].each.with_index(1) do |pitch, bar|
          counterpoint.place("#{bar}:1", :whole, pitch)
        end
      end

      its(:fitness) { is_expected.to eq HeadMusic::PENALTY_FACTOR }
    end

    context "with a missing note" do
      before do
        %w[D5 C5 B4 G4 A4 B4 C5 A4 C5 D5].each.with_index(1) do |pitch, bar|
          counterpoint.place("#{bar}:1", :whole, pitch)
        end
      end

      its(:fitness) { is_expected.to eq HeadMusic::PENALTY_FACTOR }
    end

    context "with half notes" do
      before do
        %w[D5 C5 B4 G4 A4 B4 C5 A4 C5 D5 C5 B4 G4 A4 B4 C5 A4 C5 D5].each.with_index do |pitch, pulse|
          counterpoint.place("#{pulse / 2 + 1}:#{(pulse % 2) * 2 + 1}", :half, pitch)
        end
      end

      its(:fitness) { is_expected.to be < HeadMusic::PENALTY_FACTOR }
    end
  end
end
