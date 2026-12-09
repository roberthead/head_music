require "spec_helper"

describe HeadMusic::Style::Guidelines::NoParallelPerfectWithSyncopation do
  subject(:assessment) { assess(described_class, counterpoint) }

  let(:flow) { HeadMusic::Content::Flow.new(key_signature: "D dorian") }
  let(:counterpoint) { flow.add_voice(role: :counterpoint) }
  let(:cantus_firmus_pitches) { %w[D4 F4 E4 E4 D4 G4 F4 A4 G4 F4 D4] }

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

  context "with no parallel perfect consonances" do
    before do
      # Fourth species: counterpoint enters on beat 3, ties across barlines.
      # All intervals are imperfect consonances (thirds and sixths).
      # Bar 1: rest beat 1, CP=B4 on beat 3 (M6 above D4)
      # Bar 2: B4 sustains (P4 above F4 — not perfect consonance in two-part),
      #         CP=A4 on beat 3 (M3 above F4... wait, F4 to A4 = M3)
      # Bar 3: A4 sustains (P4 above E4), CP=C5 on beat 3 (m6 above E4)
      # Bar 4: C5 sustains (m6 above E4), CP=B4 on beat 3 (P5 above E4)
      # Bar 5: B4 sustains (M6 above D4), CP=F4 on beat 3 (m3 above D4)
      # Bar 6: F4 sustains (m7 below G4), CP=B4 on beat 3 (M3 above G4)
      # Bar 7: B4 sustains (P4 above F4... skip, keep imperfect)
      # Let me just use clearly imperfect intervals throughout.
      offbeat_pitches = %w[B4 A4 C5 B4 F4 B4 A4 C5 B4 A4]
      offbeat_pitches.each_with_index do |pitch, index|
        bar = index + 1
        counterpoint.place("#{bar}:3", :half, pitch)
      end
      counterpoint.place("11:1", :whole, "D5")
    end

    it { is_expected.to be_adherent }
  end

  context "with parallel fifths across syncopation" do
    let(:cantus_firmus_pitches) { %w[D4 F4 E4 F4 D4 G4 F4 A4 G4 F4 D4] }

    before do
      # The counterpoint sounds in the second half of each bar. B4 over E4 in
      # bar 3 and C5 over F4 in bar 4 are consecutive fifths, both voices
      # having moved.
      offbeat_pitches = %w[B4 A4 B4 C5 F4 B4 A4 C5 B4 A4]
      offbeat_pitches.each_with_index do |pitch, index|
        bar = index + 1
        counterpoint.place("#{bar}:3", :half, pitch)
      end
      counterpoint.place("11:1", :whole, "D5")
    end

    its(:fitness) { is_expected.to be < 1 }

    it "marks the notes of both fifths" do
      expect(assessment.marks.map { |mark| mark.voice_events.map { |note| note.pitch.to_s }.sort }).to eq [%w[B4 C5 E4 F4]]
    end
  end

  context "with parallel octaves across syncopation" do
    let(:cantus_firmus_pitches) { %w[D4 F4 E4 F4 D4 G4 F4 A4 G4 F4 D4] }

    before do
      # E5 over E4 in bar 3 and F5 over F4 in bar 4.
      offbeat_pitches = %w[B4 A4 E5 F5 A4 B4 A4 C5 B4 A4]
      offbeat_pitches.each_with_index do |pitch, index|
        bar = index + 1
        counterpoint.place("#{bar}:3", :half, pitch)
      end
      counterpoint.place("11:1", :whole, "D5")
    end

    its(:fitness) { is_expected.to be < 1 }
  end

  context "with a fifth struck again by both voices" do
    let(:cantus_firmus_pitches) { %w[D4 F4 E4 E4 D4 G4 F4 A4 G4 F4 D4] }

    before do
      # B4 over E4 in bars 3 and 4: neither voice has moved, so nothing runs
      # parallel.
      offbeat_pitches = %w[B4 A4 B4 B4 F4 B4 A4 C5 B4 A4]
      offbeat_pitches.each_with_index do |pitch, index|
        bar = index + 1
        counterpoint.place("#{bar}:3", :half, pitch)
      end
      counterpoint.place("11:1", :whole, "D5")
    end

    it { is_expected.to be_adherent }
  end

  context "with a fifth followed by an octave (non-parallel)" do
    let(:cantus_firmus_pitches) { %w[D4 G4 D4 E4] }

    before do
      # CP=D5 at bar 1 beat 3: P8 above D4
      # Bar 2 beat 1: D5 sustained, CF=G4: P5 above G4
      # Different perfect consonance types (P8 then P5), so no parallel violation.
      counterpoint.place("1:3", :half, "D5")
      counterpoint.place("2:3", :half, "B4")
      counterpoint.place("3:3", :half, "B4")
      counterpoint.place("4:1", :whole, "B4")
    end

    it { is_expected.to be_adherent }
  end

  # Where "the two voices do not move at the same time ... all vertical
  # intervals will arise through oblique rather than parallel or contrary
  # motion" (Salzer and Schachter, p. 84).
  context "with a leap of an octave against a held tone" do
    def marks_over(cantus_firmus, abc)
      flow = HeadMusic::Notation::ABC.parse(
        species_abc(source: "example", cantus_firmus: cantus_firmus, counterpoint: abc)
      )
      assess(described_class, flow.counterpoint_voice).marks.map(&:code)
    end

    it "accepts a fifth and the twelfth above it over one cantus firmus tone" do
      expect(marks_over("D4|E4|D4|]", "A2 a2-|a2 g2|f4|]")).to be_empty
    end

    it "marks fifths where both voices move, from the fourth quarter to the first" do
      expect(marks_over("D4|E4|D4|]", "F G F A|B2 A2|F4|]")).to eq ["1:1:000 to 3:1:000"]
    end

    it "accepts bar 5 of Salzer and Schachter's Example 5-21c, F4 to F5 over B flat" do
      voice = salzer_schachter_fifth_species_example("c").counterpoint_voice

      expect(assess(described_class, voice)).to be_adherent
    end
  end
end
