require "spec_helper"

describe HeadMusic::Analysis::ImitationFinder::Line do
  def line_for(abc_line)
    flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\n#{abc_line}\n")
    described_class.new(flow.voices.first, HeadMusic::Time::MeterScale.new(flow.conductor.meter_map))
  end

  let(:quarter) { HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_WHOLE / 4 }

  describe "#notes" do
    it "gives a note the silence after it" do
      expect(line_for("c z d e|]").notes.map(&:span)).to eq [2 * quarter, quarter, quarter]
    end

    it "reads a tied note as one note with the whole span" do
      expect(line_for("c2 d2-|d2 e2|]").notes.map(&:span)).to eq [2, 4, 2].map { |quarters| quarters * quarter }
    end

    it "reads a chord by its top pitch" do
      expect(line_for("[ceg]2 d2|]").notes.map { |note| note.pitch.to_s }).to eq %w[G5 D5]
    end

    it "marks the first note and a note after a rest as entries" do
      expect(line_for("c d z e|f4|]").notes.map(&:entry)).to eq [true, false, true, false]
    end

    it "numbers the notes as the voice does" do
      line = line_for("c z d e|]")
      expect(line.notes.map(&:index)).to eq [0, 1, 2]
    end

    it "counts each bar in its own meter across a meter change" do
      line = line_for("c4|[M:3/4]d3|e3|]")
      expect(line.notes.map(&:onset)).to eq [0, 4, 7].map { |quarters| quarters * quarter }
    end
  end

  describe "#moves" do
    it "reduces a detached note and a held one to the same moves" do
      expect(line_for("c z d e|]").moves).to eq line_for("c2 d e|]").moves
    end

    it "measures each move in diatonic steps, semitones, and the time to the next note" do
      move = line_for("c2 G e|]").moves.first
      expect(move.to_h).to eq(steps: -3, semitones: -5, span: 2 * quarter)
    end
  end
end
