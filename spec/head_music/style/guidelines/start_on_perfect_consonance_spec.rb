require "spec_helper"

describe HeadMusic::Style::Guidelines::StartOnPerfectConsonance do
  subject { assess(described_class, voice) }

  let(:flow) { HeadMusic::Content::Flow.new(key_signature: "C major") }
  let(:voice) { flow.add_voice(role: "counterpoint") }

  before do
    flow.add_voice(role: "cantus firmus").tap do |voice|
      voice.place("1:1", :whole, "C4")
    end
  end

  context "with no notes" do
    it { is_expected.to be_adherent }
  end

  context "when the first note is a perfect unison" do
    before do
      voice.place("1:1", :whole, "C4")
    end

    it { is_expected.to be_adherent }
  end

  context "when the first note is an augmented unison" do
    before do
      voice.place("1:1", :whole, "C#4")
    end

    its(:fitness) { is_expected.to be <= HeadMusic::PENALTY_FACTOR }
  end

  context "when the first note is a perfect fifth above" do
    before do
      voice.place("1:1", :whole, "G4")
    end

    it { is_expected.to be_adherent }
  end

  context "when the first note is a perfect octave above" do
    before do
      voice.place("1:1", :whole, "C5")
    end

    it { is_expected.to be_adherent }
  end

  context "when the first note is a perfect fifth below" do
    before do
      voice.place("1:1", :whole, "F3")
    end

    its(:fitness) { is_expected.to be < 1 }
  end

  context "when the first note is the dominant below" do
    before do
      voice.place("1:1", :whole, "G3")
    end

    its(:fitness) { is_expected.to be < 1 }
  end

  context "when the first note is an imperfect consonance" do
    before do
      voice.place("1:1", :whole, "A")
    end

    its(:fitness) { is_expected.to be < 1 }
  end

  context "when the first note is a dissonance" do
    before do
      voice.place("1:1", :whole, "A")
    end

    its(:fitness) { is_expected.to be <= HeadMusic::PENALTY_FACTOR }
  end

  context "when the intervals are compound" do
    let(:flow) { HeadMusic::Content::Flow.new(key_signature: "G mixolydian") }
    let(:voice) do
      flow.add_voice(role: "counterpoint").tap do |voice|
        counterpoint_pitches.each.with_index(1) do |pitch, bar|
          voice.place("#{bar}:1:0", :whole, pitch)
        end
      end
    end
    let(:cantus_firmus_pitches) { %w[G3 A3 B3 A3 C B3 A3 G3] }
    let(:counterpoint_pitches) { %w[D5 C5 G A G G F# G] }

    before do
      flow.add_voice(role: "cantus firmus").tap do |voice|
        cantus_firmus_pitches.each.with_index(1) do |pitch, bar|
          voice.place("#{bar}:1:0", :whole, pitch)
        end
      end
    end

    it { is_expected.to be_adherent }
  end

  # "The initial tone remains an octave or fifth from the cantus in the upper
  # counterpoint, a unison or octave in the lower" (Salzer and Schachter,
  # p. 42). Which counterpoint it is comes from where the line mostly sits.
  context "with an upper line that dips to the cantus firmus's lowest pitch" do
    def counterpoint_over(cantus_firmus, abc)
      HeadMusic::Notation::ABC.parse(
        species_abc(source: "example", cantus_firmus: cantus_firmus, counterpoint: abc)
      ).counterpoint_voice
    end

    it "accepts the fifth that opens figure 82, whose bar 2 touches D4 under the cantus firmus" do
      expect(assess(described_class, fux_fifth_species_example("82").counterpoint_voice)).to be_adherent
    end

    it "still asks a line that sits below the cantus firmus to open on the tonic" do
      expect(assess(described_class, counterpoint_over("D4|F4|E4|D4|]", "z2 A,2|D2 C2|G,2 A,2|D,4|]"))).not_to be_adherent
    end
  end
end
