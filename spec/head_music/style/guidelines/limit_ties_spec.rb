require "spec_helper"

# Page numbers are Salzer and Schachter's, Counterpoint in Composition.
describe HeadMusic::Style::Guidelines::LimitTies do
  def assessment(abc, **config)
    flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\n#{abc}\n")
    assess(described_class, flow.voices.first, **config)
  end

  def marked_pitches(abc, **config)
    assessment(abc, **config).marks.map { |mark| mark.voice_events.map { |note| note.pitch.to_s } }
  end

  it "is a weak preference, something the student should endeavor to keep (p. 19)" do
    expect(described_class.strength).to eq :weak
  end

  it "allows two ties" do
    expect(marked_pitches("c4-|c4|d4|e4-|e4|c4|]")).to be_empty
  end

  it "marks three ties once, covering the tied notes" do
    expect(marked_pitches("c4-|c4|d4-|d4|e4-|e4|c4|]")).to eq [%w[C5 D5 E5]]
  end

  it "counts a pitch struck again as a tie" do
    expect(marked_pitches("c4|c4|d4|d4|e4|e4|c4|]")).to eq [%w[C5 C5 D5 D5 E5 E5]]
  end

  it "does not count a pitch that returns after another" do
    expect(marked_pitches("c4|d4|c4|d4|c4|d4|c4|]")).to be_empty
  end

  it "does not count a pitch that returns after a rest" do
    expect(marked_pitches("c4|z4|c4|z4|c4|z4|c4|z4|c4|]")).to be_empty
  end

  it "takes another maximum" do
    expect(marked_pitches("c4-|c4|d4|e4-|e4|c4|]", maximum: 1)).to eq [%w[C5 E5]]
  end

  it "reports too many ties" do
    expect(assessment("c4-|c4|d4-|d4|e4-|e4|c4|]").violation_key).to eq described_class.violation_key
  end

  describe "a tone held longer than two bars" do
    it "is marked when tied" do
      expect(marked_pitches("c4-|c4-|c4|d4|]")).to eq [%w[C5]]
    end

    it "is marked when struck again" do
      expect(marked_pitches("c4|c4-|c4|d4|]")).to eq [%w[C5 C5]]
    end

    it "is reported as held" do
      expect(assessment("c4-|c4-|c4|d4|]").violation_key).to eq described_class::HELD_VIOLATION_KEY
    end

    it "is marked beside the mark for too many ties" do
      expect(marked_pitches("c4-|c4-|c4|d4-|d4|c4|]")).to eq [%w[C5 D5], %w[C5]]
    end
  end

  it "marks the top voice of Example 1-82 for its three ties (p. 37)" do
    flow = salzer_schachter_three_part_example("1-82")
    expect(flow.voices.map { |voice| assess(described_class, voice).marks.length }).to eq [1, 0, 0]
  end

  ["1-83", "1-84a", "1-84b", "1-84c", "1-84d"].each do |label|
    it "marks no voice of Example #{label}" do
      flow = salzer_schachter_three_part_example(label)
      expect(flow.voices.flat_map { |voice| assess(described_class, voice).marks }).to be_empty
    end
  end

  it "names the maximum in its sentence" do
    expect(described_class.template_values({})).to include(count: 2)
  end
end
