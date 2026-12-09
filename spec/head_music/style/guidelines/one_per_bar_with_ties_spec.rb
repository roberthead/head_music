require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::OnePerBarWithTies do
  def marked_bars(abc, meter: "4/4")
    flow = HeadMusic::Notation::ABC.parse("X:1\nM:#{meter}\nL:1/4\nK:C\n#{abc}\n")
    assess(described_class, flow.voices.first).marks.map { |mark| mark.start_position.bar_number }
  end

  it "accepts a whole note in every bar" do
    expect(marked_bars("c4|d4|e4|c4|]")).to be_empty
  end

  it "accepts a note tied across a bar line, which OnePerBar marks (p. 19)" do
    expect(marked_bars("c4|d4-|d4|c4|]")).to be_empty
  end

  it "accepts a tie from the first bar and a tie into the last" do
    expect(marked_bars("c4-|c4|d4-|d4|]")).to be_empty
  end

  it "accepts a note held through three bars, which is another guideline's to limit" do
    expect(marked_bars("c4-|c4-|c4|d4|]")).to be_empty
  end

  it "accepts the note that fills a bar of another meter" do
    expect(marked_bars("c3|d3|c3|]", meter: "3/4")).to be_empty
  end

  it "marks a bar with two notes" do
    expect(marked_bars("c4|d2 e2|f4|c4|]")).to eq [2]
  end

  it "marks two notes in the first bar and in the last" do
    expect(marked_bars("c2 d2|e4|d2 c2|]")).to eq [1, 3]
  end

  it "marks a bar the voice rests through" do
    expect(marked_bars("c4|z4|e4|c4|]")).to eq [2]
  end

  it "marks a first bar the voice rests through" do
    expect(marked_bars("z4|d4|e4|c4|]")).to eq [1]
  end

  it "marks a bar whose note enters after a rest" do
    expect(marked_bars("c4|z2 d2|e4|c4|]")).to eq [2]
  end

  it "marks a bar whose note stops short" do
    expect(marked_bars("c4|d2 z2|e4|c4|]")).to eq [2]
  end

  it "marks the bar a tie ends partway through" do
    expect(marked_bars("c4|d4-|d2 e2|c4|]")).to eq [3]
  end

  it "marks a last bar that a tied note leaves early" do
    expect(marked_bars("c4|d4-|d2 z2|]")).to eq [3]
  end

  it "marks a last note that does not fill its bar" do
    expect(marked_bars("c4|d4|c2 z2|]")).to eq [3]
  end

  it "marks nothing in a voice without notes" do
    expect(marked_bars("z4|z4|]")).to be_empty
  end

  context "when another voice goes on after the voice stops" do
    def marked_bars_of_first(*lines)
      flow = chord_flow(*lines)
      assess(described_class, flow.voices.first).marks.map { |mark| mark.start_position.bar_number }
    end

    it "marks every bar the voice is silent in" do
      expect(marked_bars_of_first("e|d|z|z|]", "c|B|c|c|]", "C|G,|A,|C|]")).to eq [3, 4]
    end

    it "marks the bars of a voice whose line simply ends" do
      expect(marked_bars_of_first("e|d|]", "c|B|c|c|]", "C|G,|A,|C|]")).to eq [3, 4]
    end

    it "marks nothing in the voice that goes on" do
      expect(marked_bars_of_first("c|B|c|c|]", "e|d|]", "C|G,|A,|C|]")).to be_empty
    end
  end

  ["1-82", "1-83", "1-84a", "1-84b", "1-84c", "1-84d"].each do |label|
    it "marks no voice of Example #{label}" do
      flow = salzer_schachter_three_part_example(label)
      expect(flow.voices.flat_map { |voice| assess(described_class, voice).marks }).to be_empty
    end
  end
end
