require "spec_helper"

describe HeadMusic::Style::Guidelines::NoParallelPerfectOnDownbeats do
  subject { assess(described_class, counterpoint) }

  let(:flow) { HeadMusic::Content::Flow.new(key_signature: "D dorian") }
  let(:counterpoint) { flow.add_voice(role: :counterpoint) }
  let(:cantus_firmus_pitches) { %w[D4 F4 E4 D4 G4 F4 A4 G4 F4 E4 D4] }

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

  context "with no parallel perfect consonances on downbeats" do
    before do
      # Downbeat intervals: M6, M3, P5, P5, P5, M3, P5, P5, M3, P5, P8
      # P5 appears on bars 3,4,5 and 7,8 — but bars 3,4 is P5→P5 (parallel!)
      # Actually let me use imperfect consonances to avoid parallels
      # Bar 1: B4(M6/D4), Bar 2: A4(M3/F4), Bar 3: C5(m6/E4),
      # Bar 4: B4(M6/D4), Bar 5: B4(M3/G4), Bar 6: A4(M3/F4),
      # Bar 7: C5(m3/A4), Bar 8: B4(M3/G4), Bar 9: A4(M3/F4),
      # Bar 10: C5(m6/E4), Bar 11: D5(P8/D4)
      downbeat_pitches = %w[B4 A4 C5 B4 B4 A4 C5 B4 A4 C5 D5]
      downbeat_pitches.each_with_index do |pitch, index|
        bar = index + 1
        if bar == 11
          counterpoint.place("#{bar}:1", :whole, pitch)
        else
          counterpoint.place("#{bar}:1", :half, pitch)
          counterpoint.place("#{bar}:3", :half, pitch) # same pitch for simplicity
        end
      end
    end

    it { is_expected.to be_adherent }
  end

  context "with parallel fifths on consecutive downbeats" do
    before do
      # CF bars 1-2: D4 F4
      # Counterpoint: A4(P5/D4) on bar 1, C5(P5/F4) on bar 2 — parallel fifths!
      downbeat_pitches = %w[A4 C5 C5 B4 B4 A4 C5 B4 A4 C5 D5]
      downbeat_pitches.each_with_index do |pitch, index|
        bar = index + 1
        if bar == 11
          counterpoint.place("#{bar}:1", :whole, pitch)
        else
          counterpoint.place("#{bar}:1", :half, pitch)
          counterpoint.place("#{bar}:3", :half, pitch)
        end
      end
    end

    its(:fitness) { is_expected.to be < 1 }
  end

  context "with parallel octaves on consecutive downbeats" do
    before do
      # CF bars 1-2: D4 F4
      # Counterpoint: D5(P8/D4) on bar 1, F5(P8/F4) on bar 2 — parallel octaves!
      downbeat_pitches = %w[D5 F5 C5 B4 B4 A4 C5 B4 A4 C5 D5]
      downbeat_pitches.each_with_index do |pitch, index|
        bar = index + 1
        if bar == 11
          counterpoint.place("#{bar}:1", :whole, pitch)
        else
          counterpoint.place("#{bar}:1", :half, pitch)
          counterpoint.place("#{bar}:3", :half, pitch)
        end
      end
    end

    its(:fitness) { is_expected.to be < 1 }
  end

  context "with a fifth followed by an octave on consecutive downbeats" do
    before do
      # CF bars 1-2: D4 F4
      # Counterpoint: A4(P5/D4) on bar 1, F5(P8/F4) on bar 2 — different perfect consonances, OK
      downbeat_pitches = %w[A4 F5 C5 B4 B4 A4 C5 B4 A4 C5 D5]
      downbeat_pitches.each_with_index do |pitch, index|
        bar = index + 1
        if bar == 11
          counterpoint.place("#{bar}:1", :whole, pitch)
        else
          counterpoint.place("#{bar}:1", :half, pitch)
          counterpoint.place("#{bar}:3", :half, pitch)
        end
      end
    end

    it { is_expected.to be_adherent }
  end

  # With several notes against one, the two downbeats are judged by what
  # separates them. Salzer and Schachter give it species by species: two halves
  # leave "the impression of parallel motion" (p. 41), three intervening
  # quarters remove it (p. 64), triple meter follows second species (p. 77), a
  # consonant syncopation interposes its weight (p. 84), and "a mixed rhythm of
  # half, quarter, quarter" is allowed where the fifths are not emphasized
  # (p. 106).
  context "with several notes against one" do
    def marks_over(cantus_firmus, abc, meter: "4/4")
      flow = HeadMusic::Notation::ABC.parse(
        species_abc(source: "example", meter: meter, cantus_firmus: cantus_firmus, counterpoint: abc)
      )
      assess(described_class, flow.counterpoint_voice).marks.map(&:code)
    end

    it "marks fifths a single half note apart" do
      expect(marks_over("D4|E4|D4|]", "A2 c2|B2 A2|F4|]")).to eq ["1:1:000 to 3:1:000"]
    end

    it "accepts them four quarters apart" do
      expect(marks_over("D4|E4|D4|]", "A G A c|B c B A|F4|]")).to be_empty
    end

    it "accepts them a half and two quarters apart" do
      expect(marks_over("D4|E4|D4|]", "A2 c d|B2 A2|F4|]")).to be_empty
    end

    it "marks them where one note is struck in the second half of the bar" do
      expect(marks_over("D4|E4|D4|]", "A c d2|B2 A2|F4|]")).to eq ["1:1:000 to 3:1:000"]
    end

    it "marks them three quarters apart in triple meter" do
      expect(marks_over("D3|E3|D3|]", "A G c|B A G|F3|]", meter: "3/4")).to eq ["1:1:000 to 3:1:000"]
    end

    it "accepts a fifth held over the bar line from a consonance" do
      expect(marks_over("D4|E4|D4|]", "A2 B2-|B2 A2|F4|]")).to be_empty
    end

    it "marks a third downbeat in a row, whatever separates them" do
      expect(marks_over("D4|E4|F4|D4|]", "A G A c|B c B d|c B A G|F4|]")).to eq ["2:1:000 to 4:1:000"]
    end

    it "accepts a third in a row in a chain of fifths and sixths, held over and reached by step" do
      expect(marks_over("D4|E4|F4|G4|]", "A2 B2-|B2 c2-|c2 d2-|d2 B2|]")).to be_empty
    end

    it "marks a third octave in a row, though each is held over and reached by step" do
      expect(marks_over("D4|F4|A4|G4|]", "d2 e f-|f2 g a-|a2 g2|g4|]"))
        .to eq ["1:4:000 to 4:1:000", "2:4:000 to 5:1:000"]
    end

    it "marks a third octave in a row held over from a sixth reached by step" do
      expect(marks_over("F4|D4|B,4|]", "f2 e d-|d2 c B-|B4|]")).to eq ["1:4:000 to 4:1:000"]
    end

    it "marks a third fifth in a row held over from a third reached by step" do
      expect(marks_over("G4|E4|C4|]", "d2 c B-|B2 A G-|G4|]")).to eq ["1:4:000 to 4:1:000"]
    end

    it "marks a third in a row held over but reached by leap" do
      expect(marks_over("D4|E4|F4|G4|]", "A2 B2-|B G c2-|c2 B2|B4|]")).to eq ["1:3:000 to 4:1:000"]
    end

    it "accepts the octaves of figure 85b, bars 3 and 4, and the fifths of figure 86a, bars 9 and 10, held over the bar line" do
      marks = %w[85b 86a].map { |figure| assess(described_class, fux_fifth_species_example(figure).counterpoint_voice).marks }

      expect(marks).to all(be_empty)
    end
  end

  # "A progression from unison to octave (or the reverse) should be avoided"
  # (Salzer and Schachter, p. 18, Example 1-39).
  context "with a unison and an octave on consecutive downbeats" do
    def marked_bars(upper, lower)
      flow = chord_flow(upper, lower)
      assess(described_class, flow.voices.first).marks.map { |mark| mark.start_position.bar_number }
    end

    it "marks a unison followed by an octave" do
      expect(marked_bars("D|f|e|]", "D|F|G|]")).to eq [1]
    end

    it "marks an octave followed by a unison" do
      expect(marked_bars("e|d|E|]", "G|D|E|]")).to eq [2]
    end

    it "marks an octave followed by a double octave" do
      expect(marked_bars("d|f'|e'|]", "D|F|G|]")).to eq [1]
    end

    it "accepts a unison followed by a fifth" do
      expect(marked_bars("D|c|B|]", "D|F|G|]")).to be_empty
    end
  end

  context "with a voice that strikes its pitch again" do
    def marked_bars(upper, lower)
      flow = chord_flow(upper, lower)
      assess(described_class, flow.voices.first).marks.map { |mark| mark.start_position.bar_number }
    end

    it "accepts the other voice's leap of an octave against it, the tone having not moved" do
      expect(marked_bars("A|a|f|]", "D|D|D|]")).to be_empty
    end

    it "accepts a fifth both voices strike again" do
      expect(marked_bars("A|A|B|]", "D|D|D|]")).to be_empty
    end

    it "marks the fifths where the voice moves to another pitch" do
      expect(marked_bars("A|B|c|]", "D|E|E|]")).to eq [1]
    end
  end

  context "with a third voice moving in quarters" do
    let(:flow) do
      HeadMusic::Notation::ABC.parse(<<~ABC)
        X:1
        M:4/4
        L:1/4
        K:Ddor
        V:cantus firmus
        D4|E4|D4|]
        V:counterpoint
        A4|B4|F4|]
        V:descant
        d e f g|a g f e|d4|]
      ABC
    end

    it "still marks the fifths of the two voices that hold whole notes" do
      expect(assess(described_class, flow.counterpoint_voice).marks.map(&:code)).to eq ["1:1:000 to 3:1:000"]
    end
  end
end
