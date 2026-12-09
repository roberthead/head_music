require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::LimitParallelImperfectConsonances do
  def run_marks(upper, lower, **config)
    flow = chord_flow(upper, lower)
    assess(described_class, flow.voices.first, **config).marks
  end

  def marks_by_voice(label)
    flow = salzer_schachter_three_part_example(label)
    flow.voices.map { |voice| assess(described_class, voice).marks.length }
  end

  it "is a weak preference, a limit given in general (p. 17)" do
    expect(described_class.strength).to eq :weak
  end

  it "is judged pair by pair" do
    expect(described_class.scope).to eq :texture
  end

  it "allows three thirds in a row" do
    expect(run_marks("E|F|G|c|]", "C|D|E|C|]")).to be_empty
  end

  it "marks four thirds in a row once, covering each note of the run" do
    marks = run_marks("E|F|G|A|c|]", "C|D|E|F|C|]")
    expect(marks.map { |mark| mark.voice_events.length }).to eq [8]
  end

  it "marks four sixths in a row" do
    expect(run_marks("A|B|c|d|c|]", "C|D|E|F|C|]").length).to eq 1
  end

  it "allows thirds and sixths in alternation" do
    expect(run_marks("E|B|G|d|c|]", "C|D|E|F|C|]")).to be_empty
  end

  it "does not take a third and a tenth for one kind" do
    expect(run_marks("E|F|G|a|c|]", "C|D|E|F|C|]")).to be_empty
  end

  it "counts an interval struck again as one" do
    expect(run_marks("E|F|F|G|c|]", "C|D|D|E|C|]")).to be_empty
  end

  it "marks four that move, with one struck again among them" do
    expect(run_marks("E|F|F|G|A|c|]", "C|D|D|E|F|C|]").length).to eq 1
  end

  it "does not count perfect consonances" do
    expect(run_marks("G|A|B|c|c|]", "C|D|E|F|C|]")).to be_empty
  end

  it "takes another maximum" do
    expect(run_marks("E|F|G|c|]", "C|D|E|C|]", maximum: 2).length).to eq 1
  end

  it "names the maximum in its sentence" do
    expect(described_class.template_values({})).to include(count: 3)
  end

  describe "among three voices, where the limit holds between any two parts (p. 32)" do
    it "marks the four tenths between the outer voices of Example 1-72, in the voices that sound them" do
      expect(marks_by_voice("1-72 first")).to eq [1, 0, 1]
    end

    it "marks the four tenths of the second version of Example 1-72" do
      expect(marks_by_voice("1-72 second")).to eq [1, 0, 1]
    end

    it "marks the four tenths between the middle voice and the bass of Example 1-84c, bars 3 to 6" do
      expect(marks_by_voice("1-84c")).to eq [0, 1, 1]
    end

    it "marks nothing in Example 1-83" do
      expect(marks_by_voice("1-83")).to eq [0, 0, 0]
    end
  end
end
