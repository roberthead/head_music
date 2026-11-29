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

  describe "a tonal answer" do
    subject(:kind) { imitations_in(flow).first.kind }

    let(:subject_line) { "C2 G2|A G F E|D C D E|F2 D2|G2 G,2|C4|]" }
    let(:flow) { flow_for(upper: "z4|z4|#{answer}", lower: subject_line) }

    context "when the answer at the fifth gives the tonic for the subject's dominant at its head" do
      let(:answer) { "g2 c'2|e' d' c' b|a g a b|c'4|]" }

      it { is_expected.to eq :tonal }
    end

    context "when it answers a fourth below" do
      let(:flow) { flow_for(upper: "c2 g2|a g f e|d c d e|f2 d2|g4|c4|]", lower: "z4|z4|G,2 C2|E D C B,|A, G, A, B,|C4|]") }

      it { is_expected.to eq :tonal }
    end

    context "when the subject begins on the dominant" do
      let(:subject_line) { "G2 F2|E D C D|E F G E|F2 D2|G2 G,2|C4|]" }
      let(:answer) { "c'2 c'2|b a g a|b c' d' b|c'4|]" }

      it { is_expected.to eq :tonal }
    end

    # Bach's Invention 10: the subject turns to the dominant and the answer
    # comes home, a fourth above from there to its end.
    context "when the answer drops to the fourth and stays there" do
      let(:subject_line) { "C E G E|c B G d|B G c2|C4|C4|C4|]" }
      let(:answer) { "g b d' b|g' e' c' g'|e' c' f'2|c'4|]" }

      it { is_expected.to eq :tonal }
    end

    # The finder takes a changed head into the passage only for a tonal
    # answer, so these begin where the lines agree and are real from there.
    context "when the head gives some other note for the dominant" do
      let(:answer) { "g2 b2|e' d' c' b|a g a b|c'4|]" }

      it { is_expected.to eq :real }
    end

    context "when the head lowers a note that is not the dominant" do
      let(:answer) { "f2 d'2|e' d' c' b|a g a b|c'4|]" }

      it { is_expected.to eq :real }
    end

    context "when the changed head answers at the octave" do
      let(:answer) { "c'2 f'2|a' g' f' e'|d' c' d' e'|c'4|]" }

      it { is_expected.to eq :free }
    end

    context "when the answer at the fifth changes nothing" do
      let(:answer) { "g2 d'2|e' d' c' b|a g a b|c'4|]" }

      it { is_expected.to eq :real }
    end
  end

  describe "#transposition_number" do
    subject(:number) { imitations_in(flow_for(upper: "c2 d2|e f g2|a2 g2|c4|c4|]", lower: "z4|#{answer}")).first.transposition_number }

    {
      "a fourth below" => ["G,2 A,2|B, C D2|E2 D2|G,4|]", 5],
      "a fifth below" => ["F,2 G,2|A, _B, C2|D2 C2|F,4|]", 4],
      "an octave below" => ["C2 D2|E F G2|A2 G2|C4|]", 8],
      "a seventh below" => ["D2 E2|F G A2|B2 A2|D4|]", 2]
    }.each do |level, (answer, expected)|
      context "when the follower answers #{level}" do
        let(:answer) { answer }

        it { is_expected.to eq expected }
      end
    end

    it "counts upward as written when the follower answers above" do
      flow = flow_for(upper: "z4|g2 a2|b c' d'2|e'2 d'2|g4|]", lower: "C2 D2|E F G2|A2 G2|C4|C4|]")
      expect(imitations_in(flow).first.transposition_number).to eq 5
    end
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
