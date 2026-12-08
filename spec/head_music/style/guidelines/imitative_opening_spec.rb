require "spec_helper"

describe HeadMusic::Style::Guidelines::ImitativeOpening do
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

  def assessments(flow, **config)
    flow.voices.map { |voice| assess(described_class, voice, **config) }
  end

  def fitnesses(flow, **config)
    assessments(flow, **config).map(&:fitness)
  end

  let(:penalty) { HeadMusic::PENALTY_FACTOR }
  let(:subject_line) { "c2 d2|e f g2|a2 g2|f e d2|c4|]" }
  let(:answered_at_the_octave) { flow_for(upper: subject_line, lower: "z4|C2 D2|E F G2|A2 G2|F2 D2|C4|]") }
  let(:tonal_answer) { flow_for(upper: "z4|z4|g2 c'2|e' d' c' b|a g a b|c'4|]", lower: "C2 G2|A G F E|D C D E|F2 D2|G2 G,2|C4|]") }
  let(:changed_head) { flow_for(upper: "z4|z4|g2 b2|e' d' c' b|a g a b|c'4|]", lower: "C2 G2|A G F E|D C D E|F2 D2|G2 G,2|C4|]") }
  let(:answered_after_two_bars) { flow_for(upper: "c2 d2|e f g2|a2 g2|f e d2|c4|c4|]", lower: "z4|z4|C2 D2|E F G2|A2 G2|C4|]") }
  let(:answered_at_the_second) { flow_for(upper: subject_line, lower: "z4|d2 e2|f g a2|b2 a2|f2 d2|c4|]") }
  let(:without_imitation) { flow_for(upper: "c4|d4|e4|c4|]", lower: "C4|B,4|G,4|C4|]") }

  context "with a real imitation at the octave between the two entries" do
    it "marks neither voice" do
      expect(assessments(answered_at_the_octave)).to all(be_adherent)
    end
  end

  context "with no imitation" do
    let(:found) { assessments(without_imitation) }

    it "scores nothing in either voice" do
      expect(found.map(&:fitness)).to eq [0, 0]
    end

    it "marks the opening of both voices, the same from either voice" do
      marked = found.map { |assessment| assessment.marks.map { |mark| [mark.to_s, mark.voice_events.length] } }

      expect(marked).to eq [[["1:1:000 to 5:1:000", 8]]] * 2
    end

    it "asks for an opening in imitation" do
      expect(found.first.message).to start_with("Open in imitation")
    end
  end

  context "with a tonal answer" do
    it "marks neither voice" do
      expect(assessments(tonal_answer)).to all(be_adherent)
    end
  end

  context "with an answer whose head is changed some other way" do
    let(:found) { assessments(changed_head) }

    it "counts the imitation from where the lines agree, two notes late" do
      expect(found.map(&:fitness)).to eq [penalty**2, penalty**2]
    end

    it "marks the leader's passage and the follower's together, the same from either voice" do
      expect(found.map { |assessment| assessment.marks.map(&:to_s) }).to eq [["2:1:000 to 7:1:000"]] * 2
    end

    it "marks notes of both voices" do
      expect(found.map { |assessment| assessment.marks.first.voice_events.map(&:voice).uniq.length }).to eq [2, 2]
    end

    it "asks the follower to keep closer" do
      expect(found.first.message).to start_with("Follow the leading voice more closely")
    end
  end

  context "with four imitated notes at the entry" do
    let(:flow) { flow_for(upper: subject_line, lower: "z4|C2 D2|E F D2|C2 E2|F2 D2|C4|]") }

    it "scores the share of the finder's minimum" do
      expect(fitnesses(flow)).to eq [4 / 6.0, 4 / 6.0]
    end
  end

  context "with a note before the answer in the following voice" do
    let(:flow) { flow_for(upper: subject_line, lower: "z2 G,2|C2 D2|E F G2|A2 G2|F2 D2|C4|]") }

    it "discounts by one penalty factor" do
      expect(fitnesses(flow)).to eq [penalty, penalty]
    end
  end

  context "with an imitation that first appears in bar 4" do
    let(:flow) { flow_for(upper: "e4|d4|c4|#{subject_line}", lower: "C4|B,4|C4|z4|C2 D2|E F G2|A2 G2|F2 D2|C4|]") }

    it "costs a penalty factor for each note it is late, counted once for the two voices" do
      expect(fitnesses(flow)).to eq [penalty**3, penalty**3]
    end
  end

  context "when the leader stops as the follower enters" do
    let(:flow) { flow_for(upper: "c2 d2|e f g2|a2 g2|z4|z4|z4|z4|]", lower: "z4|z4|z4|z4|C2 D2|E F G2|A2 G2|]") }

    it "discounts by one penalty factor" do
      expect(fitnesses(flow)).to eq [penalty, penalty]
    end

    it "asks the first voice to keep moving" do
      expect(assessments(flow).first.message).to eq "Keep the first voice moving while the second enters."
    end

    it "says so only where the silence costs more than the looseness" do
      late = flow_for(upper: "c2 d2|e f g2|a2 g2|z4|z4|z4|z4|z4|]", lower: "z4|z4|z4|z4|B,2 A,2|C2 D2|E F G2|A2 G2|]")
      expect(assessments(late).first.message).to start_with("Follow the leading voice more closely")
    end
  end

  context "when the leader is silent under the answer and returns after it" do
    let(:flow) { flow_for(upper: "c2 d2|e f g2|a2 g2|z4|z4|z4|z4|c4|]", lower: "z4|z4|z4|z4|C2 D2|E F G2|A2 G2|C4|]") }

    it "discounts by one penalty factor" do
      expect(fitnesses(flow)).to eq [penalty, penalty]
    end
  end

  # Each voice states its own subject and then the other's, so the upper
  # voice's subject imitated below and the lower voice's imitated above
  # score alike.
  context "with two subjects exchanged between the voices" do
    let(:flow) { flow_for(upper: "c d e f|g2 e2|c2 e2|f e d c|c4|]", lower: "C2 E2|F E D C|C D E F|G2 E2|C4|]") }

    it "grades both voices on the same imitation, the first voice's" do
      lower = flow.voices.last
      answers = assessments(flow).map do |assessment|
        assessment.marks.flat_map(&:voice_events).select { |event| event.voice.equal?(lower) }.map { |event| event.position.to_s }.min
      end

      expect(answers).to eq %w[3:1:000 3:1:000]
    end
  end

  context "with an inversion" do
    let(:flow) { flow_for(upper: subject_line, lower: "z4|g2 f2|e d c2|B2 c2|d2 B2|c4|]") }

    it "costs one penalty factor where the opening is asked for unchanged, as it is by default" do
      expect(fitnesses(flow)).to eq [penalty, penalty]
    end
  end

  describe "changes:" do
    let(:inverted) { flow_for(upper: subject_line, lower: "z4|g2 f2|e d c2|B2 c2|d2 B2|c4|]") }
    let(:inverted_diminution) { flow_for(upper: "C2 D2|E2 F2|D2 E2|C2 G2|A4|c4|]", lower: "z4|z4|g f e d|f e g c|B c d e|c4|]") }

    it "accepts an inversion when one is asked for" do
      expect(assessments(inverted, changes: :inversion)).to all(be_adherent)
    end

    it "costs the unchanged opening one penalty factor when an inversion is asked for" do
      expect(fitnesses(answered_at_the_octave, changes: [:inversion])).to eq [penalty, penalty]
    end

    it "names the miss" do
      expect(assessments(answered_at_the_octave, changes: [:inversion]).first.message).to start_with("Restate the opening in the form asked for")
    end

    it "costs one penalty factor for each change made and not asked for, and each asked for and not made" do
      found = [[], [:inversion], [:augmentation], %i[inversion diminution]].map do |changes|
        (fitnesses(inverted_diminution, changes: changes, transposition: nil).first / fitnesses(inverted_diminution, changes: nil, transposition: nil).first).round(6)
      end
      expect(found).to eq [penalty**2, penalty, penalty**3, 1].map { |factor| factor.round(6) }
    end

    it "accepts any change when nil" do
      expect(assessments(inverted, changes: nil)).to all(be_adherent)
    end

    it "names the changes it accepts" do
      expect { described_class.with(changes: [:retrograde]) }
        .to raise_error(ArgumentError, "changes: :retrograde is not one of inversion, augmentation, diminution")
    end
  end

  describe "offset:" do
    it "accepts the delay asked for in bars" do
      expect(assessments(answered_at_the_octave, offset: 1)).to all(be_adherent)
    end

    it "scores half for twice the delay asked for" do
      expect(fitnesses(answered_after_two_bars, offset: 1)).to eq [0.5, 0.5]
    end

    it "scores half for half the delay asked for" do
      expect(fitnesses(answered_at_the_octave, offset: 2)).to eq [0.5, 0.5]
    end

    it "takes a fraction of a bar" do
      expect(fitnesses(answered_at_the_octave, offset: 0.5)).to eq [0.5, 0.5]
    end

    it "takes a rhythmic duration" do
      expect(fitnesses(answered_at_the_octave, offset: "whole")).to eq fitnesses(answered_at_the_octave, offset: 1)
    end

    it "measures a duration against the delay, not against the bar" do
      expect(fitnesses(answered_at_the_octave, offset: :half)).to eq [0.5, 0.5]
    end

    it "measures a duration in its own length where the bar is another" do
      flow = flow_for(meter: "3/4", upper: "c d e|f d g|e2 c|d3|c3|]", lower: "z3|C D E|F D G|E2 C|C3|]")
      expect(fitnesses(flow, offset: "half")).to eq [2 / 3.0, 2 / 3.0]
    end

    it "names the miss" do
      expect(assessments(answered_at_the_octave, offset: 2).first.message).to eq "Bring in the second voice after the delay asked for."
    end
  end

  describe "kind:" do
    it "accepts a real imitation as real" do
      expect(assessments(answered_at_the_octave, kind: :real)).to all(be_adherent)
    end

    it "scores a tonal answer at its exact share, charged once, when real imitation is asked for" do
      expect(fitnesses(tonal_answer, kind: :real)).to eq [0.8, 0.8]
    end

    it "names the miss" do
      expect(assessments(tonal_answer, kind: :real).first.message).to eq "Give the kind of answer asked for, real or tonal."
    end

    it "accepts a tonal answer in full when tonal or free imitation is asked for" do
      expect(%i[tonal free].map { |kind| fitnesses(tonal_answer, kind: kind) }).to all eq [1, 1]
    end

    it "discounts a real imitation by one penalty factor when a tonal answer is asked for" do
      expect(fitnesses(answered_at_the_octave, kind: :tonal)).to eq [penalty, penalty]
    end

    it "discounts a changed head that is no tonal answer by one penalty factor more when one is asked for" do
      expect(fitnesses(changed_head, kind: :tonal)).to eq [penalty**3, penalty**3]
    end

    it "permits a real imitation when free imitation is asked for" do
      expect(assessments(answered_at_the_octave, kind: :free)).to all(be_adherent)
    end

    it "discounts an inversion exact to the semitone by one penalty factor when real imitation is asked for" do
      flow = flow_for(upper: "d2 e2|f g a2|b2 a2|d4|]", lower: "z4|d2 c2|B A G2|F2 G2|d4|]")
      expect(fitnesses(flow, kind: :real)).to eq [penalty, penalty]
    end
  end

  describe "transposition:" do
    answers = {
      "unison" => "z4|c2 d2|e f g2|a2 g2|f2 d2|c4|]",
      "octave" => "z4|C2 D2|E F G2|A2 G2|F2 D2|C4|]",
      "fifth" => "z4|G,2 A,2|B, C D2|E2 D2|F2 D2|C4|]",
      "fourth" => "z4|F,2 G,2|A, _B, C2|D2 C2|F2 D2|C4|]"
    }

    answers.each do |interval, answer|
      it "accepts imitation at the #{interval} by default" do
        expect(assessments(flow_for(upper: subject_line, lower: answer))).to all(be_adherent)
      end
    end

    # Named for the level answered at: an answer on G is at the fifth whether
    # it lies a fifth above the subject or a fourth below.
    it "reads an answer a fourth below as the fifth" do
      flow = flow_for(upper: subject_line, lower: answers.fetch("fifth"))
      expect([fitnesses(flow, transposition: 5), fitnesses(flow, transposition: 4)]).to eq [[1, 1], [penalty, penalty]]
    end

    it "reads an answer a fifth below as the fourth" do
      flow = flow_for(upper: subject_line, lower: answers.fetch("fourth"))
      expect([fitnesses(flow, transposition: 4), fitnesses(flow, transposition: 5)]).to eq [[1, 1], [penalty, penalty]]
    end

    it "discounts imitation at the second by one penalty factor by default" do
      expect(fitnesses(answered_at_the_second)).to eq [penalty, penalty]
    end

    it "discounts by a penalty factor for each step from the nearest interval allowed" do
      expect(fitnesses(answered_at_the_octave, transposition: 5)).to eq [penalty**3, penalty**3]
    end

    it "names the setting missed furthest where more than one is missed" do
      messages = [[5, 2], [7, 8]].map { |interval, bars| assessments(answered_at_the_octave, transposition: interval, offset: bars).first.message }
      expect(messages).to eq ["Imitate at the interval asked for.", "Bring in the second voice after the delay asked for."]
    end

    it "counts a seventh as a step from the octave" do
      flow = flow_for(upper: subject_line, lower: "z4|D2 E2|F G A2|B2 A2|F2 D2|C4|]")
      expect(fitnesses(flow)).to eq [penalty, penalty]
    end

    it "counts an octave as a step from the unison" do
      expect(fitnesses(answered_at_the_octave, transposition: 1)).to eq [penalty, penalty]
    end

    it "accepts imitation at the second when asked for by name" do
      expect(assessments(answered_at_the_second, transposition: :major_second)).to all(be_adherent)
    end

    it "accepts a list of intervals" do
      expect(assessments(answered_at_the_second, transposition: ["P5", 2])).to all(be_adherent)
    end

    it "accepts anything when nil" do
      expect(assessments(answered_at_the_second, transposition: nil)).to all(be_adherent)
    end

    it "names the miss" do
      expect(assessments(answered_at_the_second).first.message).to eq "Imitate at the interval asked for."
    end
  end

  describe ".with" do
    it "normalizes its settings" do
      config = described_class.with(offset: 0.5, kind: "real", transposition: [:perfect_twelfth, "P4", 8]).config
      expect(config).to eq(offset: Rational(1, 2), kind: :real, transposition: [4, 5, 8], changes: [])
    end

    it "reads a duration" do
      expect(described_class.with(offset: :dotted_half).config[:offset]).to eq HeadMusic::Rudiment::RhythmicDuration.get("dotted half")
    end

    it "defaults to any delay and kind at the unison, octave, fifth, or fourth, unchanged" do
      expect(described_class.with.config).to eq(offset: nil, kind: nil, transposition: [1, 4, 5, 8], changes: [])
    end

    it "names the kinds it accepts" do
      expect { described_class.with(kind: :strict) }.to raise_error(ArgumentError, "kind: :strict is not one of real, tonal, free")
    end

    it "takes a DiatonicInterval" do
      interval = HeadMusic::Analysis::DiatonicInterval.get("major sixth")
      expect(described_class.with(transposition: interval).config[:transposition]).to eq [6]
    end

    {
      "an unknown kind" => {kind: :strict},
      "an offset of zero" => {offset: 0},
      "a negative offset" => {offset: -1},
      "an endless offset" => {offset: Float::INFINITY},
      "an unreadable duration" => {offset: "zzz"},
      "a number name that could be major or minor" => {transposition: :third},
      "an unreadable interval" => {transposition: "zzz"},
      "a compound interval number" => {transposition: 9},
      "an empty list of intervals" => {transposition: []}
    }.each do |description, settings|
      it "refuses #{description}" do
        expect { described_class.with(**settings) }.to raise_error(ArgumentError, /#{settings.keys.first}:/)
      end
    end
  end

  describe "the sentences" do
    it "renders each violation" do
      expect(described_class.render_violations({}).map { |sentence| sentence.split(/[:,]/).first }).to eq [
        "Open in imitation", "Follow the leading voice more closely", "Keep the first voice moving while the second enters.", "Bring in the second voice after the delay asked for.",
        "Give the kind of answer asked for", "Imitate at the interval asked for.", "Restate the opening in the form asked for"
      ]
    end

    it "has a name and an instruction" do
      item = described_class.with
      expect([item.name, item.instruction]).to eq [
        "Imitative opening",
        "Open in imitation: let one voice begin alone, then bring in the other with the same opening while the first continues."
      ]
    end
  end

  context "with one voice" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nc2 d2|e4|]\n") }

    it "leaves the missing voice to the gates" do
      expect(assessments(flow)).to all(be_adherent)
    end
  end

  context "with an empty voice" do
    let(:flow) { flow_for(upper: subject_line, lower: "z4|z4|z4|z4|z4|]") }

    it "leaves it to the gates" do
      expect(assessments(flow)).to all(be_adherent)
    end
  end

  describe "Bach's two-part inventions" do
    fixtures = File.expand_path("../../../fixtures/notation", __dir__)

    def kern_opening(fixtures, number)
      HeadMusic::Notation::Kern.parse(File.read(File.join(fixtures, "kern", "bach_invention_#{number}_opening.krn")))
    end

    let(:invention_one) do
      HeadMusic::Notation::MusicXML.parse(File.read(File.join(fixtures, "music_xml", "bach_invention_01.head_music.musicxml")))
    end

    it "accepts the opening of No. 1" do
      expect(assessments(invention_one)).to all(be_adherent)
    end

    it "accepts No. 1 as answered after half a bar" do
      expect(assessments(invention_one, offset: 0.5)).to all(be_adherent)
    end

    it "scores No. 1 at half when one bar is asked for" do
      expect(fitnesses(invention_one, offset: 1)).to eq [0.5, 0.5]
    end

    %w[04 08 10].each do |number|
      it "accepts the opening of No. #{number.to_i}" do
        expect(assessments(kern_opening(fixtures, number))).to all(be_adherent)
      end
    end
  end
end
