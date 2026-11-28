require "spec_helper"

describe HeadMusic::Style::Guidelines::PreferContraryMotion do
  subject { assess(described_class, counterpoint) }

  let(:flow) { HeadMusic::Content::Flow.new(key_signature: "D dorian") }

  let(:cantus_firmus_pitches) { %w[D4 F4 E4 D4 G4 F4 A4 G4 F4 E4 D4] }
  let(:counterpoint_pitches) { [] }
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

  context "with one note" do
    let(:counterpoint_pitches) { %w[F4] }

    it { is_expected.to be_adherent }
  end

  context "when the notes coincide with no cantus firmus downbeat" do
    let(:counterpoint_pitches) { [] }

    before do
      counterpoint.place("12:1:0", :whole, "F4")
      counterpoint.place("13:1:0", :whole, "G4")
    end

    it { is_expected.to be_adherent }
  end

  context "with all parallel motion" do
    let(:counterpoint_pitches) { %w[F4 A4 G4 F4 B4 A4 C5 B4 A4 G4 F4] }

    its(:fitness) { is_expected.to be < HeadMusic::PENALTY_FACTOR }
  end

  context "with half direct motion" do
    let(:counterpoint_pitches) { %w[D5 A4 G4 B4 D5 F5 A5 D5 A4 C5 D5] }
    let(:cantus_firmus_pitches) { %w[D4 F4 E4 D4 G4 F4 A4 G4 F4 E4 D4] }

    it { is_expected.to be_adherent }
  end

  context "with a little more than half direct motion" do
    let(:counterpoint_pitches) { %w[D5 A4 G4 B4 D5 C5 E5 D5 A4 C5 D5] }

    its(:fitness) { is_expected.to be < 1 }
  end

  context "with mostly contrary motion" do
    let(:counterpoint_pitches) { %w[D5 A4 B4 C5 B4 D5 C5 D5 A4 C5 D5] }

    it { is_expected.to be_adherent }
  end

  # Motion is read into each downbeat from the sonority before it, so a line
  # that ties into its downbeats moves obliquely however the downbeats lie.
  context "with several notes against one" do
    def counterpoint_over(cantus_firmus, abc)
      HeadMusic::Notation::ABC.parse(
        species_abc(source: "example", cantus_firmus: cantus_firmus, counterpoint: abc)
      ).counterpoint_voice
    end

    it "accepts syncopations whose downbeats rise and fall with the cantus firmus" do
      expect(assess(described_class, counterpoint_over("D4|E4|F4|G4|]", "z2 f2-|f2 g2-|g2 a2-|a2 b2|]"))).to be_adherent
    end

    it "marks the same downbeats struck note against note" do
      expect(assess(described_class, counterpoint_over("D4|E4|F4|G4|]", "f4|g4|a4|b4|]")).marks_count).to eq 3
    end

    it "marks quarters that follow the cantus firmus into each downbeat, though the downbeats fall against it" do
      voice = counterpoint_over("D4|E4|F4|G4|]", "a g f e|g f d e|f e c d|e4|]")

      expect(assess(described_class, voice).marks_count).to eq 3
    end

    it "accepts figure 82, tied into most of its downbeats" do
      expect(assess(described_class, fux_fifth_species_example("82").counterpoint_voice)).to be_adherent
    end
  end
end
