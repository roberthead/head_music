require "spec_helper"

describe HeadMusic::Analysis::Imitation do
  def flow_for(upper:, lower:, meter: "4/4")
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:#{meter}
      L:1/4
      K:C
      V:upper
      #{upper}
      V:lower
      #{lower}
    ABC
  end

  def imitations_in(flow, **options)
    HeadMusic::Analysis::ImitationFinder.new(flow, **options).imitations
  end

  context "with a real imitation at the octave after one bar of 3/4" do
    subject(:imitation) { imitations_in(flow).first }

    let(:flow) { flow_for(meter: "3/4", upper: "c d e|f d g|e2 c|d3|c3|]", lower: "z3|C D E|F D G|E2 C|C3|]") }
    let(:upper) { flow.voices.first }
    let(:lower) { flow.voices.last }

    its(:leader) { is_expected.to be upper }
    its(:follower) { is_expected.to be lower }
    its(:length) { is_expected.to eq 8 }
    its(:leader_notes) { are_expected.to eq upper.notes.first(8) }
    its(:follower_notes) { are_expected.to eq lower.notes.first(8) }
    its(:leader_notes) { are_expected.to be_frozen }
    its("leader_position.to_s") { is_expected.to eq "1:1:000" }
    its("follower_position.to_s") { is_expected.to eq "2:1:000" }
    its("leader_end_position.to_s") { is_expected.to eq "4:1:000" }
    its("follower_end_position.to_s") { is_expected.to eq "5:1:000" }
    its(:leader_index) { is_expected.to eq 0 }
    its(:follower_index) { is_expected.to eq 0 }
    its(:lag) { is_expected.to eq 0 }
    its(:delay) { is_expected.to eq HeadMusic::Rudiment::RhythmicDuration.get("dotted half").fraction }
    its(:delay_in_bars) { is_expected.to eq 1 }
    its("transposition.name") { is_expected.to eq "perfect octave" }
    its(:transposition_direction) { is_expected.to eq :descending }
    its(:duration_scale) { is_expected.to eq 1 }
    its(:changes) { are_expected.to eq [] }
    its(:interval_match) { is_expected.to eq 1.0 }
    its(:duration_match) { is_expected.to eq 1.0 }
    its(:exact_match) { is_expected.to eq 1.0 }
    its(:match) { is_expected.to eq 1.0 }
    its(:kind) { is_expected.to eq :real }

    it { is_expected.to be_frozen }
    it { is_expected.to be_unchanged }
    it { is_expected.to be_real }
    it { is_expected.not_to be_inverted }
    it { is_expected.not_to be_augmented }
    it { is_expected.not_to be_diminished }
    it { is_expected.not_to be_self_imitation }

    it "describes itself in one line" do
      expect(imitation.to_s).to eq(
        "1:1:000 to 4:1:000 followed at 2:1:000 to 5:1:000: 8 notes, delay 3/4, " \
        "perfect octave descending, unchanged, intervals 1.00, durations 1.00"
      )
    end
  end

  context "when the follower keeps the steps but not the semitones" do
    subject(:imitation) { imitations_in(flow).first }

    let(:flow) { flow_for(upper: "c2 d2|e f g2|a2 g2|c4|]", lower: "z4|D2 E2|F G A2|B2 A2|D4|]") }

    its("transposition.name") { is_expected.to eq "minor seventh" }
    its(:interval_match) { is_expected.to eq 1.0 }
    its(:exact_match) { is_expected.to be < 1 }
    its(:kind) { is_expected.to eq :free }

    it { is_expected.to be_unchanged }
    it { is_expected.not_to be_real }
  end

  context "with an imitation at the unison" do
    subject(:imitation) { imitations_in(flow).first }

    let(:flow) { flow_for(upper: "c2 d2|e f g2|a2 g2|c4|]", lower: "z4|c2 d2|e f g2|a2 g2|c4|]") }

    its("transposition.name") { is_expected.to eq "perfect unison" }
    its(:transposition_direction) { is_expected.to eq :none }
  end

  context "with an inverted diminution" do
    subject(:imitation) { imitations_in(flow).first }

    let(:flow) { flow_for(upper: "C2 D2|E2 F2|D2 E2|C2 G2|A4|c4|]", lower: "z4|z4|g f e d|f e g c|B c d e|c4|]") }

    its(:changes) { are_expected.to eq %i[inversion diminution] }
    its(:duration_scale) { is_expected.to eq Rational(1, 2) }
    its(:kind) { is_expected.to eq :free }

    it { is_expected.to be_inverted }
    it { is_expected.to be_diminished }
    it { is_expected.not_to be_unchanged }
    it { is_expected.not_to be_real }

    it "names its changes in its description" do
      expect(imitation.to_s).to include("inversion and diminution")
    end
  end
end
