require "spec_helper"

describe HeadMusic::Analysis::MelodicInterval do
  subject(:melodic_interval) { described_class.new(note_d4, note_g4) }

  let(:voice) { HeadMusic::Content::Voice.new }
  let(:pitch_d4) { HeadMusic::Rudiment::Pitch.get("D4") }
  let(:pitch_e4) { HeadMusic::Rudiment::Pitch.get("E4") }
  let(:pitch_g4) { HeadMusic::Rudiment::Pitch.get("G4") }
  let(:note_d4) { HeadMusic::Content::Note.new("D4", :quarter, voice, "2:1") }
  let(:note_g4) { HeadMusic::Content::Note.new("G4", :quarter, voice, "2:3") }

  its(:first_pitch) { is_expected.to eq pitch_d4 }
  its(:second_pitch) { is_expected.to eq pitch_g4 }
  its(:pitches) { are_expected.to eq [pitch_d4, pitch_g4] }

  its(:diatonic_interval) { is_expected.to eq "perfect fourth" }
  its(:to_s) { is_expected.to eq "ascending perfect fourth" }
  its(:high_pitch) { is_expected.to eq pitch_g4 }
  its(:low_pitch) { is_expected.to eq pitch_d4 }

  it { is_expected.to be_moving }
  it { is_expected.to be_ascending }
  it { is_expected.not_to be_descending }

  context "with an enharmonic respelling" do
    subject(:melodic_interval) { described_class.new(HeadMusic::Rudiment::Pitch.get("B#3"), HeadMusic::Rudiment::Pitch.get("C4")) }

    it "repeats the sound while naming the written step" do
      expect([melodic_interval.direction, melodic_interval.diatonic_interval.name]).to eq [:none, "diminished second"]
    end

    it { is_expected.to be_repetition }
  end

  describe "#spells_consonant_triad_with?" do
    let(:pitch_b4) { HeadMusic::Rudiment::Pitch.get("B4") } # rubocop:disable RSpec/IndexedLet
    let(:pitch_b_flat_4) { HeadMusic::Rudiment::Pitch.get("Bb4") } # rubocop:disable RSpec/IndexedLet
    let(:pitch_c4) { HeadMusic::Rudiment::Pitch.get("C4") } # rubocop:disable RSpec/IndexedLet
    let(:pitch_g6) { HeadMusic::Rudiment::Pitch.get("G6") } # rubocop:disable RSpec/IndexedLet
    let(:pitch_b2) { HeadMusic::Rudiment::Pitch.get("B2") } # rubocop:disable RSpec/IndexedLet

    specify do
      described_class.new(pitch_g4, pitch_b4)
      expect(melodic_interval).to be_spells_consonant_triad_with(described_class.new(pitch_g4, pitch_b4))
      expect(melodic_interval).to be_spells_consonant_triad_with(described_class.new(pitch_g4, pitch_b_flat_4))
      expect(melodic_interval).to be_spells_consonant_triad_with(described_class.new(pitch_g6, pitch_b2))

      expect(melodic_interval).not_to be_spells_consonant_triad_with(described_class.new(pitch_g4, pitch_c4))
    end

    it "is false when either interval is a step" do
      step = described_class.new(pitch_d4, pitch_e4)
      leap = described_class.new(pitch_g4, pitch_b4)
      expect(step).not_to be_spells_consonant_triad_with(leap)
      expect(leap).not_to be_spells_consonant_triad_with(step)
    end

    it "is false when the combined pitches number fewer than three" do
      first = described_class.new(pitch_d4, pitch_g4)
      second = described_class.new(pitch_g4, pitch_d4)
      expect(first).not_to be_spells_consonant_triad_with(second)
    end
  end

  describe "delegation to the diatonic interval" do
    it "raises NoMethodError for a method the diatonic interval does not answer" do
      expect { melodic_interval.definitely_not_a_method }.to raise_error(NoMethodError)
    end
  end
end
