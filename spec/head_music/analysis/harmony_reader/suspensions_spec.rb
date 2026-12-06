require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Suspensions do
  subject(:suspensions) { described_class.new(beats, HeadMusic::Analysis::HarmonyReader::Lines.new(beats)) }

  def flow_for(upper, lower, unit: "1/8")
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:#{unit}\nK:C\nV:upper\n#{upper}\nV:lower\n#{lower}\n")
  end

  # Each suspended note with its beat's position and its resolution.
  def found
    beats.flat_map do |beat|
      beats.notes_in(beat).filter_map do |note|
        resolution = suspensions.resolution(note, beat)
        [beat.position.to_s, note.pitch.to_s, resolution.pitch.to_s] if resolution
      end
    end
  end

  let(:beats) { HeadMusic::Analysis::HarmonyReader::Beats.new(flow) }

  context "with a seventh held over a bass that moves, resolving inside the beat" do
    let(:flow) { flow_for("e4 d3 c|B4 z4|]", "C4 C2 E2|G4 z4|]") }

    it "finds the suspension in the beat it is dissonant in, with the note it resolves to" do
      expect(found).to eq [["1:4:000", "D5", "C5"]]
    end
  end

  context "with a suspension that lasts its beat while the note struck against it holds" do
    let(:flow) { flow_for("z c- c B", "z E D2", unit: "1/4") }

    it "resolves as the beat ends" do
      expect(found).to eq [["1:3:000", "C5", "B4"]]
    end
  end

  context "with a suspension in the lower voice" do
    let(:flow) { flow_for("e4 d4|e8|]", "C6 B,2|C8|]") }

    it "finds it there" do
      expect(found).to eq [["1:3:000", "C4", "B3"]]
    end
  end

  context "when the held note steps down to another dissonance" do
    let(:flow) { flow_for("e4 a b c'2|c'8|]", "G,6 F,2|E,8|]") }

    it "finds none, since the note struck against it was the passing one" do
      expect(found).to eq []
    end
  end

  context "when the note struck against it leaves before the held note does" do
    let(:flow) { flow_for("g4 g4|f8|]", "E4 F2 E2|D8|]") }

    it "finds none" do
      expect(found).to eq []
    end
  end

  context "when the held note is consonant with the note struck against it" do
    let(:flow) { flow_for("z B- | B c", "z F | E2", unit: "1/4") }

    it "finds none, though it steps on" do
      expect(found).to eq []
    end
  end

  context "when the held note leaps away or steps up" do
    let(:flow) { flow_for("e4 d2 g2|d4 d2 e2|c8|]", "C4 C4|B,4 C4|C8|]") }

    it "finds none" do
      expect(found).to eq []
    end
  end
end
