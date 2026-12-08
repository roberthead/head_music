require "spec_helper"

describe HeadMusic::Style::Guidelines::SequentialPassage do
  def flow_for(upper:, lower:)
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:upper\n#{upper}\nV:lower\n#{lower}\n")
  end

  def assessments(flow, **config)
    flow.voices.map { |voice| assess(described_class, voice, **config) }
  end

  def fitnesses(flow, **config)
    assessments(flow, **config).map(&:fitness)
  end

  let(:penalty) { HeadMusic::PENALTY_FACTOR }
  let(:free_bass) { "C2 E2|F2 D2|G2 C2|G,4|C4|]" }
  let(:three_statements) { flow_for(upper: "e g f e|d f e d|c e d c|B4|c4|]", lower: free_bass) }
  let(:two_statements) { flow_for(upper: "e g f e|d f e d|c2 e2|B4|c4|]", lower: free_bass) }
  let(:cut_short) { flow_for(upper: "e g f e|d f e d|c e B2|c4|c4|]", lower: free_bass) }
  let(:real) { flow_for(upper: "c d e c|d e ^f d|e ^f ^g e|c'4|c'4|]", lower: free_bass) }
  let(:in_the_bass) { flow_for(upper: "c2 e2|f2 d2|g2 c2|B4|c4|]", lower: "E G F E|D F E D|C E D C|G,4|C4|]") }
  let(:without_sequence) { flow_for(upper: "c4|d4|e4|c4|]", lower: "C4|B,4|G,4|C4|]") }

  context "with a melodic sequence of three statements over a free bass" do
    it "marks neither voice" do
      expect(assessments(three_statements)).to all(be_adherent)
    end

    it "leaves no mark" do
      expect(assessments(three_statements).map(&:marks)).to eq [[], []]
    end
  end

  context "with the sequence in the lower voice only" do
    it "marks neither voice" do
      expect(assessments(in_the_bass)).to all(be_adherent)
    end
  end

  context "with no sequence" do
    let(:found) { assessments(without_sequence) }

    it "scores nothing in either voice" do
      expect(found.map(&:fitness)).to eq [0, 0]
    end

    it "marks the whole of each voice" do
      expect(found.map { |assessment| assessment.marks.first.to_s }).to eq ["1:1:000 to 5:1:000", "1:1:000 to 5:1:000"]
    end

    it "asks for a sequence" do
      expect(found.first.message).to start_with("Include a sequence: no pattern")
    end
  end

  context "with two statements" do
    let(:found) { assessments(two_statements) }

    it "scores two thirds in both voices when three are asked" do
      expect(found.map(&:fitness)).to eq [2 / 3.0, 2 / 3.0]
    end

    it "asks for the sequence to be carried further" do
      expect(found.map(&:message)).to all start_with("Carry the sequence further")
    end

    it "marks the sequence and the notes under it in the other voice, the same from either voice" do
      marked = found.map { |assessment| assessment.marks.map { |mark| [mark.to_s, mark.voice_events.map { |event| event.position.to_s }.sort] } }

      expect(marked).to eq [[["1:1:000 to 3:1:000", %w[1:1:000 1:1:000 1:2:000 1:3:000 1:3:000 1:4:000 2:1:000 2:1:000 2:2:000 2:3:000 2:3:000 2:4:000]]]] * 2
    end

    it "marks nothing when two are asked" do
      expect(assessments(two_statements, statements: 2)).to all(be_adherent)
    end
  end

  it "scores three statements at three quarters when four are asked" do
    expect(fitnesses(three_statements, statements: 4)).to eq [0.75, 0.75]
  end

  it "counts a third statement cut to two of four notes for a third" do
    expect(fitnesses(cut_short)).to eq [(1 + 1 + 1 / 3.0) / 3] * 2
  end

  describe "offset:" do
    it "accepts the offset asked, in bars or as a duration" do
      expect([1, "whole"].flat_map { |offset| assessments(three_statements, offset: offset) }).to all(be_adherent)
    end

    it "scores the smaller offset over the larger" do
      expect(fitnesses(three_statements, offset: 0.5)).to eq [0.5, 0.5]
    end

    it "names the miss" do
      expect(assessments(three_statements, offset: 0.5).map(&:message)).to all eq("Restate the pattern at the distance asked for.")
    end
  end

  describe "transposition:" do
    it "accepts the interval asked, by name, by number, or in a list" do
      expect([:major_second, 2, [2, 5]].flat_map { |interval| assessments(three_statements, transposition: interval) }).to all(be_adherent)
    end

    it "costs a penalty factor a step away" do
      expect(fitnesses(three_statements, transposition: 3)).to eq [penalty, penalty]
    end

    it "names the miss" do
      expect(assessments(three_statements, transposition: 3).map(&:message)).to all eq("Move the pattern by the interval asked for.")
    end
  end

  describe "direction:" do
    let(:found) { assessments(three_statements, direction: :ascending) }

    it "accepts the direction asked" do
      expect(assessments(three_statements, direction: :descending)).to all(be_adherent)
    end

    it "costs a penalty factor the other way" do
      expect(found.map(&:fitness)).to eq [penalty, penalty]
    end

    it "names the direction as the miss" do
      expect(found.map(&:message)).to all eq("Move the pattern in the direction asked for.")
    end
  end

  describe "kind:" do
    it "scores a diatonic sequence by the semitones it keeps when a real one is asked" do
      expect(fitnesses(three_statements, kind: :real)).to eq [1 / 3.0, 1 / 3.0]
    end

    it "names the miss" do
      expect(assessments(three_statements, kind: :real).map(&:message)).to all start_with("Restate the pattern exactly")
    end

    it "names the setting missed furthest where more than one is missed" do
      expect(assessments(three_statements, kind: :real, direction: :ascending).map(&:message)).to all start_with("Restate the pattern exactly")
    end

    it "accepts a real sequence when one is asked" do
      expect(assessments(real, kind: :real)).to all(be_adherent)
    end

    it "permits a real sequence when a free one is asked" do
      expect(assessments(real, kind: :free)).to all(be_adherent)
    end
  end

  context "with a sequence of two statements and one of three" do
    let(:flow) { flow_for(upper: "c e d c|d f e d|g4|g b a g|a c' b a|b d' c' b|c'4|]", lower: "C4|D4|E4|E4|F4|G4|C4|]") }

    it "grades the better one" do
      expect(assessments(flow)).to all(be_adherent)
    end
  end

  context "with a sequence in each voice, one of them as asked" do
    let(:flow) { flow_for(upper: "e g f e|d f e d|c e d c|B4|c4|]", lower: "C E D C|D F E D|E G F E|G,4|C4|]") }

    it "grades both voices on the one that fits" do
      expect(assessments(flow, direction: :ascending)).to all(be_adherent)
    end
  end

  context "with a sequence in each voice that misses alike" do
    let(:flow) { flow_for(upper: "e g f e|d f e d|c e d c|B4|c4|c4|c4|]", lower: "C4|C4|C4|C4|E G F E|D F E D|C E D C|]") }

    it "marks both voices at the earlier voice's sequence" do
      found = assessments(flow, direction: :ascending)
      expect(found.map { |assessment| assessment.marks.first.to_s }).to eq ["1:1:000 to 4:1:000", "1:1:000 to 4:1:000"]
    end
  end

  context "with one voice" do
    def melody(line)
      HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\n#{line}\n").voices.first
    end

    it "grades the voice on its own sequences" do
      expect(assess(described_class, melody("e g f e|d f e d|c e d c|B4|c4|]"))).to be_adherent
    end

    it "scores nothing without one" do
      expect(assess(described_class, melody("c4|d4|e4|c4|]")).fitness).to eq 0
    end
  end

  context "with an empty voice" do
    let(:flow) { flow_for(upper: "e g f e|d f e d|c2 e2|B4|c4|]", lower: "z4|z4|z4|z4|z4|]") }

    it "marks the sounding voice's sequence from either voice, leaving the silence to the gates" do
      expect(assessments(flow).map { |assessment| assessment.marks.map(&:to_s) }).to eq [["1:1:000 to 3:1:000"]] * 2
    end
  end

  context "with a sequence the other voice plays through a rest" do
    let(:flow) { flow_for(upper: "z4|z4|z4|c4|c4|]", lower: "E G F E|D F E D|C2 E2|G,4|C4|]") }

    it "marks the sequence alone, the same from either voice" do
      expect(assessments(flow).map { |assessment| assessment.marks.map(&:to_s) }).to eq [["1:1:000 to 3:1:000"]] * 2
    end
  end

  context "with voices of unequal length and no sequence" do
    let(:flow) { flow_for(upper: "c4|d4|e4|c4|d4|c4|]", lower: "C4|B,4|G,4|C4|]") }

    it "marks the whole of both voices, from either voice" do
      expect(assessments(flow).map { |assessment| assessment.marks.map(&:to_s) }).to eq [["1:1:000 to 7:1:000"]] * 2
    end
  end

  describe ".with" do
    it "normalizes its settings" do
      config = described_class.with(statements: 4, offset: 0.5, kind: "real", transposition: [:major_second, "m3"], direction: "descending").config
      expect(config).to eq(statements: 4, offset: Rational(1, 2), kind: :real, transposition: [2, 3], direction: :descending)
    end

    it "defaults to three statements moving any way" do
      expect(described_class.with.config).to eq(statements: 3, offset: nil, kind: nil, transposition: nil, direction: nil)
    end

    {
      "one statement" => {statements: 1},
      "a fraction of a statement" => {statements: 2.5},
      "an unknown direction" => {direction: :sideways},
      "an unknown kind" => {kind: :strict},
      "an offset of zero" => {offset: 0},
      "an unreadable duration" => {offset: "zzz"},
      "an unreadable interval" => {transposition: "zzz"},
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
        "Include a sequence", "Carry the sequence further", "Move the pattern in the direction asked for.",
        "Restate the pattern at the distance asked for.", "Restate the pattern exactly", "Move the pattern by the interval asked for."
      ]
    end

    it "has a name and an instruction" do
      item = described_class.with
      expect([item.name, item.instruction]).to eq [
        "Sequence",
        "Include a sequence: state a pattern of three or more notes, then restate it at once, each time a step or more higher or lower."
      ]
    end
  end

  describe "Bach's two-part inventions" do
    fixtures = File.expand_path("../../../fixtures/notation", __dir__)

    def kern_opening(fixtures, number)
      HeadMusic::Notation::Kern.parse(File.read(File.join(fixtures, "kern", "bach_invention_#{number}_opening.krn")))
    end

    it "accepts No. 1" do
      flow = HeadMusic::Notation::MusicXML.parse(File.read(File.join(fixtures, "music_xml", "bach_invention_01.head_music.musicxml")))
      expect(assessments(flow)).to all(be_adherent)
    end

    %w[04 08 10].each do |number|
      it "accepts No. #{number.to_i}" do
        expect(assessments(kern_opening(fixtures, number))).to all(be_adherent)
      end
    end

    it "accepts the three statements of No. 4, bars 5 to 10, as moving down a second two bars apart" do
      expect(assessments(kern_opening(fixtures, "04"), offset: 2, transposition: 2, direction: :descending)).to all(be_adherent)
    end
  end
end
