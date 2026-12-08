require "spec_helper"

describe HeadMusic::Style::Guidelines::NoParallelPerfectAcrossBarline do
  subject { assess(described_class, counterpoint) }

  let(:flow) { HeadMusic::Content::Flow.new(key_signature: "D dorian") }
  let(:counterpoint) { flow.add_voice(role: :counterpoint) }
  let(:cantus_firmus_pitches) { %w[D4 F4 E4 D4] }

  before do
    flow.add_voice(role: :cantus_firmus).tap do |voice|
      cantus_firmus_pitches.each.with_index(1) do |pitch, bar|
        voice.place("#{bar}:1", :whole, pitch)
      end
    end
  end

  context "with no notes" do
    it { is_expected.to be_adherent }
  end

  context "with a weak-beat note in the final bar (no following downbeat)" do
    before do
      # A weak-beat note in the last cantus firmus bar has no cantus firmus
      # note after it, so there is no next downbeat to compare against.
      counterpoint.place("1:1", :half, "A4")
      counterpoint.place("4:3", :half, "A4")
    end

    it { is_expected.to be_adherent }
  end

  context "with a weak-beat note beyond the cantus firmus range" do
    before do
      # The counterpoint note is in a bar where the cantus firmus is silent,
      # so the harmonic interval has only one note and is skipped.
      counterpoint.place("5:3", :half, "A4")
    end

    it { is_expected.to be_adherent }
  end

  context "with a weak-beat note whose following downbeat has no counterpoint note" do
    before do
      # A half note on the weak beat of bar 1 releases before the bar 2
      # downbeat, so only the cantus firmus sounds there and the next-downbeat
      # interval has a single note.
      counterpoint.place("1:3", :half, "A4")
    end

    it { is_expected.to be_adherent }
  end

  context "with no parallel perfect consonances across barlines" do
    before do
      # All imperfect consonances on weak beats and following downbeats
      # Bar 1: B4(M6/D4) B4(M6/D4) — weak beat M6
      # Bar 2: A4(M3/F4) — downbeat M3 — M6→M3, OK
      # Bar 2: A4(M3/F4) — weak beat M3
      # Bar 3: C5(m6/E4) — downbeat m6 — M3→m6, OK
      counterpoint.place("1:1", :half, "B4")
      counterpoint.place("1:3", :half, "B4")
      counterpoint.place("2:1", :half, "A4")
      counterpoint.place("2:3", :half, "A4")
      counterpoint.place("3:1", :half, "C5")
      counterpoint.place("3:3", :half, "C5")
      counterpoint.place("4:1", :whole, "A4")
    end

    it { is_expected.to be_adherent }
  end

  context "with parallel fifths from weak beat to next downbeat" do
    before do
      # Bar 1: B4(M6/D4) A4(P5/D4) — weak beat P5
      # Bar 2: C5(P5/F4) — downbeat P5 — parallel fifths across barline!
      counterpoint.place("1:1", :half, "B4")
      counterpoint.place("1:3", :half, "A4")
      counterpoint.place("2:1", :half, "C5")
      counterpoint.place("2:3", :half, "A4")
      counterpoint.place("3:1", :half, "B4")
      counterpoint.place("3:3", :half, "C5")
      counterpoint.place("4:1", :whole, "A4")
    end

    its(:fitness) { is_expected.to eq HeadMusic::PENALTY_FACTOR }
  end

  context "with parallel octaves from weak beat to next downbeat" do
    before do
      # Bar 1: B4(M6/D4) D5(P8/D4) — weak beat P8
      # Bar 2: F5(P8/F4) — downbeat P8 — parallel octaves across barline!
      counterpoint.place("1:1", :half, "B4")
      counterpoint.place("1:3", :half, "D5")
      counterpoint.place("2:1", :half, "F5")
      counterpoint.place("2:3", :half, "A4")
      counterpoint.place("3:1", :half, "B4")
      counterpoint.place("3:3", :half, "C5")
      counterpoint.place("4:1", :whole, "A4")
    end

    its(:fitness) { is_expected.to eq HeadMusic::PENALTY_FACTOR }
  end

  context "with a fifth on weak beat followed by an octave on next downbeat" do
    before do
      # Bar 1: B4(M6/D4) A4(P5/D4) — weak beat P5
      # Bar 2: F5(P8/F4) — downbeat P8 — different perfect consonances, OK
      counterpoint.place("1:1", :half, "B4")
      counterpoint.place("1:3", :half, "A4")
      counterpoint.place("2:1", :half, "F5")
      counterpoint.place("2:3", :half, "A4")
      counterpoint.place("3:1", :half, "B4")
      counterpoint.place("3:3", :half, "C5")
      counterpoint.place("4:1", :whole, "A4")
    end

    it { is_expected.to be_adherent }
  end

  # "Immediately consecutive fifths, octaves, and unisons -- that is those from
  # fourth to first quarter -- must, of course, be excluded. Fifths and octaves
  # with one intervening tone (from third to first quarter) are also incorrect.
  # With two intervening tones (second to first beat) take care not to
  # emphasize the intervals through a leap" (Salzer and Schachter, p. 64).
  context "with quarter notes" do
    def marks_over(cantus_firmus, abc)
      flow = HeadMusic::Notation::ABC.parse(
        species_abc(source: "example", cantus_firmus: cantus_firmus, counterpoint: abc)
      )
      assess(described_class, flow.counterpoint_voice).marks.map(&:code)
    end

    it "marks fifths from the fourth quarter to the first" do
      expect(marks_over("D4|E4|D4|]", "F G F A|B2 A2|F4|]")).to eq ["1:1:000 to 3:1:000"]
    end

    it "marks fifths with one tone between" do
      expect(marks_over("D4|G4|F4|]", "F G A c|d2 c2|A4|]")).to eq ["1:1:000 to 3:1:000"]
    end

    it "accepts fifths with two tones between, all by step" do
      expect(marks_over("D4|G4|F4|]", "B A B c|d2 c2|A4|]")).to be_empty
    end

    it "marks fifths with two tones between where the first is leapt into" do
      expect(marks_over("D4|G4|F4|]", "F A B c|d2 c2|A4|]")).to eq ["1:1:000 to 3:1:000"]
    end

    it "marks fifths with two tones between where the second is leapt into" do
      expect(marks_over("D4|G4|F4|]", "B A F B|d2 c2|A4|]")).to eq ["1:1:000 to 3:1:000"]
    end

    it "accepts fifths with three tones between, though the first is leapt into" do
      expect(marks_over("D4|G4|F4|]", "F A B/2 c/2 e|d2 c2|A4|]")).to be_empty
    end

    # The second fifth is not struck: the octave before it is held over the
    # bar line, and syncopation "produces only oblique motion" (p. 84).
    it "accepts a fifth held over the bar line with one tone between" do
      expect(marks_over("D4|G4|F4|]", "F A d2-|d c B2|A4|]")).to be_empty
    end

    it "accepts figure 86a, bar 6 beat 2 to bar 7, two stepwise quarters between" do
      expect(assess(described_class, fux_fifth_species_example("86a").counterpoint_voice)).to be_adherent
    end

    it "accepts bars 4 and 5 of Mozart's exercise, Salzer and Schachter's Example 5-21g, the second fifth held over" do
      expect(assess(described_class, salzer_schachter_fifth_species_example("g").counterpoint_voice)).to be_adherent
    end
  end

  context "with a third voice moving in eighths" do
    let(:flow) do
      HeadMusic::Notation::ABC.parse(<<~ABC)
        X:1
        M:4/4
        L:1/4
        K:Ddor
        V:cantus firmus
        D4|E4|D4|]
        V:counterpoint
        F2 A2|B2 A2|F4|]
        V:descant
        d2 e/2 f/2 g/2 a/2|b4|a4|]
      ABC
    end

    it "counts only the tones of the two voices between their fifths" do
      expect(assess(described_class, flow.counterpoint_voice).marks.map(&:code)).to include "1:1:000 to 3:1:000"
    end

    it "measures the octaves against the descant, from its last eighth to the downbeat" do
      expect(assess(described_class, flow.counterpoint_voice).marks.map(&:code)).to include "1:3:000 to 3:1:000"
    end
  end

  context "when asked from either voice" do
    def flow_over(cantus_firmus, counterpoint)
      HeadMusic::Notation::ABC.parse(species_abc(source: "example", cantus_firmus: cantus_firmus, counterpoint: counterpoint))
    end

    def marked(voice)
      assess(described_class, voice).marks.map { |mark| [mark.code, mark.voice_events.map { |event| [event.voice.role.to_s, event.position.to_s] }.sort] }
    end

    def marks_from_each_voice(cantus_firmus, counterpoint)
      flow = flow_over(cantus_firmus, counterpoint)
      [marked(flow.counterpoint_voice), marked(flow.cantus_firmus_voice)]
    end

    it "marks the notes of both voices, the same from the cantus firmus" do
      from_counterpoint, from_cantus_firmus = marks_from_each_voice("D4|E4|D4|]", "F G F A|B2 A2|F4|]")

      expect(from_counterpoint).to eq [["1:1:000 to 3:1:000", [["cantus firmus", "1:1:000"], ["cantus firmus", "2:1:000"], ["counterpoint", "1:4:000"], ["counterpoint", "2:1:000"]]]]
      expect(from_cantus_firmus).to eq from_counterpoint
    end

    it "takes the weak-beat fifth the other voice strikes against a held note" do
      from_counterpoint, from_cantus_firmus = marks_from_each_voice("D2 D,2|F4|D4|]", "A4|c4|d4|]")

      expect(from_counterpoint.map(&:first)).to eq ["1:1:000 to 3:1:000"]
      expect(from_cantus_firmus).to eq from_counterpoint
    end

    it "counts the leap of a voice that strikes a tone between" do
      from_counterpoint, from_cantus_firmus = marks_from_each_voice("D2 B,2|G4|F4|]", "B A B c|d2 c2|A4|]")

      expect(from_counterpoint.map(&:first)).to eq ["1:1:000 to 3:1:000"]
      expect(from_cantus_firmus).to eq from_counterpoint
    end

    it "ignores the leap of a voice that holds its tone through the tones between" do
      expect(marks_from_each_voice("D4|G4|F4|]", "B A B c|d2 c2|A4|]")).to eq [[], []]
    end

    it "accepts a fifth whose upper tone is struck again as the lower leaps an octave" do
      expect(marks_from_each_voice("D4|D,4|D4|]", "A2 A2|A4|F4|]")).to eq [[], []]
    end

    it "takes a rest between as no tone" do
      expect(marks_from_each_voice("D4|E4|D4|]", "F G A z|B2 A2|F4|]").map(&:length)).to eq [1, 1]
    end

    it "finds nothing against a silent cantus firmus" do
      expect(marks_from_each_voice("z4|z4|z4|]", "F G F A|B2 A2|F4|]")).to eq [[], []]
    end
  end
end
