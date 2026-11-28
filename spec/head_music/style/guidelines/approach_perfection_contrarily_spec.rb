require "spec_helper"

describe HeadMusic::Style::Guidelines::ApproachPerfectionContrarily do
  subject { assess(described_class, counterpoint) }

  let(:flow) { HeadMusic::Content::Flow.new(key_signature: "C major") }
  let(:cantus_firmus_pitches) { [] }
  let(:counterpoint) do
    flow.add_voice(role: :counterpoint).tap do |voice|
      counterpoint_pitches.each.with_index(1) do |pitch, bar|
        voice.place("#{bar}:1:0", :whole, pitch)
      end
    end
  end

  before do
    flow.add_voice(role: :cantus_firmus).tap do |voice|
      cantus_firmus_pitches.each.with_index(1) do |pitch, bar|
        voice.place("#{bar}:1:0", :whole, pitch)
      end
    end
  end

  context "with no notes" do
    let(:counterpoint_pitches) { [] }

    it { is_expected.to be_adherent }
  end

  context "with perfect harmonic intervals" do
    context "when approached by contrary motion" do
      let(:counterpoint_pitches) { %w[C5 B A] }
      let(:cantus_firmus_pitches) { %w[C E F] }

      it { is_expected.to be_adherent }
    end

    context "when approached by similar motion" do
      let(:counterpoint_pitches) { %w[C5 G C5] }
      let(:cantus_firmus_pitches) { %w[C E F] }

      its(:fitness) { is_expected.to eq HeadMusic::PENALTY_FACTOR }
    end

    context "when approached by parallel motion" do
      let(:counterpoint_pitches) { %w[C5 A B] }
      let(:cantus_firmus_pitches) { %w[C D E] }

      its(:fitness) { is_expected.to be <= HeadMusic::PENALTY_FACTOR }
    end

    context "when approached by oblique motion" do
      let(:counterpoint_pitches) { %w[C5 B B] }
      let(:cantus_firmus_pitches) { %w[C D E] }

      it { is_expected.to be_adherent }
    end
  end

  # The motion into a downbeat is read from the sonority struck just before
  # it. "Syncopated rhythm, in two-part texture, produces only oblique motion.
  # Therefore, the problem of hidden fifths and octaves will arise only when
  # the syncopations are temporarily abandoned" (Salzer and Schachter, pp. 84-85).
  context "with several notes against one" do
    def counterpoint_over(cantus_firmus, abc)
      HeadMusic::Notation::ABC.parse(
        species_abc(source: "example", cantus_firmus: cantus_firmus, counterpoint: abc)
      ).counterpoint_voice
    end

    it "accepts a fifth tied into, though the downbeats rise together" do
      expect(assess(described_class, counterpoint_over("D4|G4|F4|]", "F2 d2-|d c B c|A4|]"))).to be_adherent
    end

    it "marks the same fifth struck on the downbeat" do
      expect(assess(described_class, counterpoint_over("D4|G4|F4|]", "F2 A2|d c B c|A4|]")).marks_count).to eq 1
    end

    it "marks a fifth reached in similar motion from the fourth quarter, though the downbeats move contrarily" do
      voice = counterpoint_over("F4|E4|D4|]", "A G c d|B A G E|F4|]")

      expect(assess(described_class, voice).marks.map(&:code)).to eq ["1:1:000 to 3:1:000"]
    end

    it "accepts the fifth in bar 7 of figure 86a, reached by contrary motion from the fourth quarter" do
      expect(assess(described_class, fux_fifth_species_example("86a").counterpoint_voice)).to be_adherent
    end
  end
end
