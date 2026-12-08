require "spec_helper"

describe HeadMusic::Style::Guidelines::AvoidOverlappingVoices do
  subject(:guideline) { assess(described_class, counterpoint) }

  let(:flow) { HeadMusic::Content::Flow.new(key_signature: "D dorian") }
  let(:cantus_firmus) { flow.add_voice(role: :cantus_firmus) }
  let(:counterpoint) { flow.add_voice(role: :counterpoint) }

  # The tones of each mark, as "position pitch", in order.
  def tones(assessment)
    assessment.marks.map do |mark|
      mark.voice_events.map { |event| "#{event.position.code} #{event.pitch}" }.sort
    end
  end

  def tones_over(cantus_firmus, abc)
    flow = HeadMusic::Notation::ABC.parse(
      species_abc(source: "example", cantus_firmus: cantus_firmus, counterpoint: abc)
    )
    tones(assess(described_class, flow.counterpoint_voice))
  end

  it { expect(violation_text(described_class)).not_to be_empty }

  it { expect(described_class).to be_texture }

  # Counted rather than timed. Each lookup scans a whole line, so a lookup at
  # each attack would grow with the square of the length; one walk along each
  # line asks the same few times however long the lines are.
  def lookups_over(bars)
    flow = HeadMusic::Notation::ABC.parse(
      species_abc(source: "example", cantus_firmus: "D4|" * bars + "]", counterpoint: "a b c' b|" * bars + "]")
    )
    count = 0
    flow.voices.product(%i[notes note_at]).each do |line, lookup|
      allow(line).to receive(lookup).and_wrap_original { |original, *args| (count += 1) && original.call(*args) }
    end
    assess(described_class, flow.counterpoint_voice)
    count
  end

  it "walks each line once rather than looking up a tone at each attack" do
    expect(lookups_over(16)).to eq(lookups_over(8)).and be_positive
  end

  context "with one note against one" do
    before do
      cantus_firmus_pitches.each.with_index(1) do |pitch, bar|
        cantus_firmus.place("#{bar}:1", :whole, pitch)
      end
      counterpoint_pitches.each.with_index(1) do |pitch, bar|
        counterpoint.place("#{bar}:1", :whole, pitch)
      end
    end

    context "when the voices do not cross or overlap" do
      let(:cantus_firmus_pitches) { %w[C D E F G F E D C] }
      let(:counterpoint_pitches) { %w[C5 B G A B A G B C5] }

      it { is_expected.to be_adherent }
    end

    context "when the cantus firmus below leaps past the tone the counterpoint has just left" do
      let(:cantus_firmus_pitches) { %w[C D E D A F E D C] }
      let(:counterpoint_pitches) { %w[C5 B G F C5 A G B C5] }

      it "marks the tone the counterpoint has left and the tone the cantus firmus leaps to" do
        expect(tones(guideline)).to eq [["4:1:000 F4", "5:1:000 A4"]]
      end

      it "finds the same overlap from the cantus firmus" do
        expect(tones(assess(described_class, cantus_firmus))).to eq tones(guideline)
      end
    end

    context "when the counterpoint below rises past the tone the cantus firmus has just left" do
      let(:cantus_firmus_pitches) { %w[E4 A4 G4] }
      let(:counterpoint_pitches) { %w[C4 F4 E4] }

      it "marks the tone it rises to and the tone the cantus firmus has left" do
        expect(tones(guideline)).to eq [["1:1:000 E4", "2:1:000 F4"]]
      end

      it "finds the same overlap from the cantus firmus" do
        expect(tones(assess(described_class, cantus_firmus))).to eq tones(guideline)
      end
    end

    context "when there are no notes in the counterpoint" do
      let(:cantus_firmus_pitches) { %w[C D E D A F E D C] }
      let(:counterpoint_pitches) { %w[] }

      it { is_expected.to be_adherent }
    end

    context "when there are no notes in the cantus firmus" do
      let(:cantus_firmus_pitches) { %w[] }
      let(:counterpoint_pitches) { %w[C5 B G F C5 A G B C5] }

      it { is_expected.to be_adherent }
    end

    context "when the counterpoint has one note" do
      let(:cantus_firmus_pitches) { %w[C D E] }
      let(:counterpoint_pitches) { %w[G] }

      it { is_expected.to be_adherent }
    end

    # Each motion out of a unison is an overlap, though the two share a tone.
    context "when the voices leave a unison together and return to it" do
      let(:cantus_firmus_pitches) { %w[D4 F4 E4 D4] }
      let(:counterpoint_pitches) { %w[D4 F4 E4 G4] }

      it "marks each motion once, the same from either voice" do
        expect([tones(guideline), tones(assess(described_class, cantus_firmus))])
          .to all(eq [["1:1:000 D4", "2:1:000 F4"], ["2:1:000 F4", "3:1:000 E4"]])
      end
    end

    # With no side to read, both voices leave the unison past each other's
    # tone; that is one motion, so one overlap.
    context "when the voices never sound apart" do
      let(:cantus_firmus_pitches) { %w[D4 F4 E4] }
      let(:counterpoint_pitches) { %w[D4 F4] }

      it "marks the motion out of the unison once, with all four tones" do
        expect(tones(guideline)).to eq [["1:1:000 D4", "1:1:000 D4", "2:1:000 F4", "2:1:000 F4"]]
      end
    end
  end

  context "when the voices first sound together in the last bar" do
    before do
      counterpoint.place("1:1", :whole, "C5")
      counterpoint.place("2:1", :whole, "D5")
      cantus_firmus.place("2:1", :whole, "C4")
    end

    it { is_expected.to be_adherent }
  end

  # "If, without crossing parts, the lower voice moves to a tone higher than
  # the preceding tone of the upper voice, or if the upper voice descends to a
  # tone lower than the previous one of the lower voice, the parts are said to
  # overlap" (Salzer and Schachter, p. 19). The preceding tone is the one the
  # other voice has just left, not its note a bar away.
  context "with several notes against one" do
    it "accepts a line that has left its tone before the cantus firmus passes it" do
      expect(tones_over("D4|G4|F4|]", "F2 A2|B2 c2|A4|]")).to be_empty
    end

    it "marks the tone the line has just left where the cantus firmus moves past it" do
      expect(tones_over("D4|G4|F4|]", "A2 F2|B2 c2|A4|]")).to eq [["1:3:000 F4", "2:1:000 G4"]]
    end

    it "marks the tone that descends past the one the cantus firmus has just left" do
      expect(tones_over("G4|D4|E4|]", "B2 d2|F2 A2|G4|]")).to eq [["1:1:000 G4", "2:1:000 F4"]]
    end

    it "reads across the line's own rest to the tone it last sounded" do
      expect(tones_over("D4|G4|F4|]", "F2 z2|B2 c2|A4|]")).to eq [["1:1:000 F4", "2:1:000 G4"]]
    end

    it "measures against the tone the line has just left, not the one it held when the other voice last sounded" do
      expect(tones_over("C4|z4|g4|]", "e4|a4|b4|]")).to be_empty
    end

    it "marks a tied tone at its attack" do
      expect(tones_over("C4|E4|A4|]", "c2 G2-|G4|c4|]")).to eq [["1:3:000 G4", "3:1:000 A4"]]
    end

    it "accepts figure 85a, whose line leaves A3 for A4 before the cantus firmus reaches C4" do
      expect(assess(described_class, fux_fifth_species_example("85a").counterpoint_voice)).to be_adherent
    end
  end

  context "when the voices cross" do
    it "leaves the crossing to AvoidCrossingVoices" do
      expect(tones_over("G4|F4|E4|]", "B4|E4|G4|]")).to be_empty
    end

    # Bars 3 and 4 are crossed, and there the counterpoint rises past the
    # tone the cantus firmus has just left.
    it "finds no overlap between two crossed sonorities, from either voice" do
      flow = HeadMusic::Notation::ABC.parse(
        species_abc(source: "example", cantus_firmus: "C,4|D,4|G,4|C4|E,4|F,4|C,4|]", counterpoint: "c4|B4|E,4|A,4|G4|A4|c4|]")
      )

      expect(flow.voices.map { |voice| tones(assess(described_class, voice)) }).to all(be_empty)
    end

    it "does not count the crossings of figure 82, bar 2, and figure 84a, bar 6, a second time" do
      marks = %w[82 84a].map { |figure| assess(described_class, fux_fifth_species_example(figure).counterpoint_voice).marks }

      expect(marks).to all(be_empty)
    end

    it "does not count the four crossed bars of Fux's first-species figure 14 a second time" do
      figure = fux_first_species_examples.detect { |example| example.source == "fux chapter one figure 14" }

      expect(assess(described_class, figure.counterpoint_voice)).to be_adherent
    end
  end

  # Recorded verdicts. Both lines leave a unison upward together, which is an
  # overlap by the definition above: "Unless the cantus descends, the unison
  # will bring about either an overlap or a crossing of parts" (pp. 19-20).
  context "with an overlap out of a unison in a published line" do
    it "marks bar 2 of Fux's first-species figure 21, which opens on a unison" do
      figure = fux_first_species_examples.detect { |example| example.source == "Fux chapter one figure 21" }

      expect(assess(described_class, figure.counterpoint_voice).marks.map(&:code)).to eq ["1:1:000 to 3:1:000"]
    end

    it "marks bar 4 of Salzer and Schachter's Example 5-21b, after the unison on the fourth quarter of bar 3" do
      voice = salzer_schachter_fifth_species_example("b").counterpoint_voice

      expect(assess(described_class, voice).marks.map(&:code)).to eq ["3:1:000 to 4:2:000"]
    end
  end

  context "with three voices" do
    subject(:guideline) { assess(described_class, alto) }

    let(:flow) { HeadMusic::Content::Flow.new(key_signature: "C major") }
    let(:soprano) { flow.add_voice(role: :soprano) }
    let(:alto) { flow.add_voice(role: :alto) }
    let(:bass) { flow.add_voice(role: :bass) }

    def place(voice, pitches)
      pitches.each.with_index(1) { |pitch, bar| voice.place("#{bar}:1", :whole, pitch) if pitch }
    end

    context "when the lower voice rises to the alto's tone, past the one the alto has just left" do
      before do
        place(soprano, %w[G5 A5 G5])
        place(alto, %w[E5 F5 E5])
        place(bass, %w[C4 F5 C4])
      end

      it "marks the tone the alto has left, and the tone it then descends to out of the unison" do
        expect(tones(guideline)).to eq [["1:1:000 E5", "2:1:000 F5"], ["2:1:000 F5", "3:1:000 E5"]]
      end
    end

    context "when the higher voice descends past the tone the alto has just left" do
      before do
        place(soprano, %w[G5 D5 G5])
        place(alto, %w[E5 C5 B4])
        place(bass, %w[C4 D4 C4])
      end

      it "marks the tone the alto has left and the tone the soprano descends to" do
        expect(tones(guideline)).to eq [["1:1:000 E5", "2:1:000 D5"]]
      end
    end

    context "when the lower voice returns after a bar's silence, above the tone the alto has just left" do
      before do
        place(soprano, %w[G5 A5 B5])
        place(alto, %w[E5 F5 A5])
        place(bass, ["C4", nil, "G5"])
      end

      it "marks that tone, not the one the alto held when the lower voice last sounded" do
        expect(tones(guideline)).to eq [["2:1:000 F5", "3:1:000 G5"]]
      end
    end

    context "when the outer voices overlap the alto on both sides" do
      before do
        place(soprano, %w[G5 D5 G5])
        place(alto, %w[E5 B4 D5])
        place(bass, %w[C4 C4 C5])
      end

      it "finds each overlap once, in the analysis against the voice that made it" do
        expect(tones(guideline)).to eq [["1:1:000 E5", "2:1:000 D5"], ["2:1:000 B4", "3:1:000 C5"]]
      end

      it "finds the same overlaps from the voices that made them" do
        expect(tones(assess(described_class, soprano)) + tones(assess(described_class, bass)))
          .to include(*tones(guideline))
      end
    end

    context "when no voices overlap" do
      before do
        place(soprano, %w[G5 A5 G5])
        place(alto, %w[E5 F5 E5])
        place(bass, %w[C4 D4 C4])
      end

      it { is_expected.to be_adherent }
    end

    context "when the lower voice stops early" do
      before do
        place(soprano, %w[G5])
        place(alto, %w[E5 F5])
        place(bass, %w[C4])
      end

      it { is_expected.to be_adherent }
    end
  end
end
