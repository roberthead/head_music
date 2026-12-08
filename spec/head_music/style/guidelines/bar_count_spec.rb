require "spec_helper"

describe HeadMusic::Style::Guidelines::BarCount do
  # Eight bars in the upper voice; the lower voice enters a bar late.
  let(:flow) do
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/4
      K:C
      V:upper
      e4|f4|g4|a4|g4|f4|d4|c4|]
      V:lower
      z4|D4|E4|F4|E4|D4|B,4|C4|]
    ABC
  end
  let(:upper) { flow.voices.first }
  let(:lower) { flow.voices.last }

  def assessment(bars, voice = upper)
    described_class.with(bars).assess(voice, :secondary)
  end

  def flow_assessment(bars, of: flow)
    described_class.with(bars).assess_flow(of, :secondary, voices: of.voices)
  end

  def marked(result)
    result.marks.map { |mark| [mark.code, mark.fitness, mark.voice_events.to_set] }
  end

  def parse(*lines)
    voices = lines.each_with_index.map { |line, index| "V:#{index + 1}\n#{line}" }.join("\n")
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\n#{voices}\n")
  end

  it "judges the flow" do
    expect(described_class.scope).to eq :flow
  end

  describe "within the limits" do
    [8, 8..12, 8.., ..8, 6...9].each do |bars|
      it "accepts eight bars for #{bars.inspect}" do
        expect(assessment(bars)).to be_adherent
      end
    end

    it "counts from the first entry of either voice, so a staggered entry is no missing bar" do
      expect(assessment(8, lower)).to be_adherent
    end
  end

  describe "a short passage" do
    it "draws one mark, on every note of both voices, with fitness actual over minimum" do
      result = assessment(10..)

      expect(result.marks.length).to eq 1
      expect(result.marks.first.voice_events).to match_array(upper.notes + lower.notes)
      expect(result.fitness).to be_within(0.0001).of(0.8)
    end

    it "gives the same mark whichever voice asks" do
      expect(marked(assessment(10.., lower))).to eq marked(assessment(10..))
    end

    it "draws one mark in a flow-level assessment, scored as either voice is" do
      result = flow_assessment(10..)

      expect(marked(result)).to eq marked(assessment(10..))
      expect(result.fitness).to be_within(0.0001).of(0.8)
    end

    it "reads an exclusive range's end as one bar less" do
      expect(assessment(9...12)).not_to be_adherent
      expect(assessment(..9)).to be_adherent
      expect(assessment(...8)).not_to be_adherent
    end
  end

  describe "a long passage" do
    let(:past_the_limit) { (upper.notes + lower.notes).select { |note| note.position.bar_number > 6 } }

    it "draws one mark, on the notes of both voices in the bars past the limit" do
      result = assessment(..6)

      expect(result.marks.map(&:code)).to eq ["7:1:000 to 9:1:000"]
      expect(result.marks.first.voice_events).to match_array(past_the_limit)
    end

    it "scores the overage by its share of the flow's notes" do
      expect(assessment(..6).fitness).to be_within(0.0001).of(HeadMusic::PENALTY_FACTOR**(4.0 / 15))
      expect(assessment(..6).fitness).to be > assessment(..4).fitness
    end

    it "gives the same mark whichever voice asks" do
      expect(marked(assessment(..6, lower))).to eq marked(assessment(..6))
    end

    it "draws one mark in a flow-level assessment, scored as either voice is" do
      result = flow_assessment(..6)

      expect(marked(result)).to eq marked(assessment(..6))
      expect(result.fitness).to eq assessment(..6).fitness
    end
  end

  describe "a final note tied across the barline" do
    let(:tied) { parse("e4|f4|g4|a4|g4|f4|d4|c4-|c4|]", "C4|D4|E4|F4|E4|D4|B,4|C4-|C4|]") }

    it "counts the bar the note is held into" do
      expect(flow_assessment(9, of: tied)).to be_adherent
      expect(flow_assessment(8, of: tied)).not_to be_adherent
    end

    it "marks the held note as sounding past the limit" do
      expect(flow_assessment(8, of: tied).marks.first.voice_events).to match_array(tied.voices.map { |voice| voice.notes.last })
    end
  end

  describe "a rest after the last note" do
    let(:rested) { parse("e4|f4|g4|a4|g4|f4|d4|c4|z4|]", "C4|D4|E4|F4|E4|D4|B,4|C4|z4|]") }

    it "adds no bar" do
      expect(flow_assessment(8, of: rested)).to be_adherent
    end
  end

  describe "a silent voice" do
    let(:duet) { parse("e4|f4|g4|a4|g4|f4|d4|c4|]", "z4|z4|z4|z4|z4|z4|z4|z4|]") }

    it "leaves the length to the voice that sounds, marked the same whichever voice asks" do
      sounding, silent = duet.voices

      expect(marked(assessment(10.., silent))).to eq marked(assessment(10.., sounding))
      expect(assessment(10.., silent).marks.first.voice_events).to match_array(sounding.notes)
    end
  end

  describe "three voices" do
    let(:trio) { parse("e4|f4|g4|a4|g4|f4|d4|c4|]", "c4|c4|c4|c4|c4|c4|B4|c4|]", "C4|D4|E4|F4|E4|D4|B,4|C4|]") }

    it "penalises the length once in a flow-level assessment, not once for each pair" do
      result = flow_assessment(..6, of: trio)

      expect(result.marks.length).to eq 1
      expect(result.marks.first.voice_events.length).to eq 6
      expect(result.fitness).to be_within(0.0001).of(HeadMusic::PENALTY_FACTOR**(6.0 / 24))
    end

    it "penalises the length once in each voice's assessment" do
      fitnesses = trio.voices.map { |voice| assessment(..6, voice).fitness }

      expect(fitnesses).to all(be_within(0.0001).of(HeadMusic::PENALTY_FACTOR**(6.0 / 24)))
    end
  end

  describe ".with" do
    it "reads an Integer as an exact count" do
      expect(described_class.with(8).config).to eq(bars: 8..8)
    end

    it "rejects anything else" do
      expect { described_class.with("eight") }.to raise_error(ArgumentError, /Integer or a Range/)
    end
  end

  describe ".template_values" do
    it "gives a range its limits as integers beside the words" do
      expect(described_class.template_values(bars: 8..12)).to include(minimum_bars: 8, maximum_bars: 12)
    end

    it "counts an exclusive end as one bar less" do
      expect(described_class.template_values(bars: 8...13)).to include(maximum_bars: 12)
    end
  end

  describe "wording" do
    {
      8 => "Write eight bars.",
      1 => "Write one bar.",
      (8..) => "Write at least eight bars.",
      (..12) => "Write no more than twelve bars.",
      (8...13) => "Write between eight and twelve bars."
    }.each do |bars, sentence|
      it "says #{sentence.inspect} for #{bars.inspect}" do
        expect(described_class.with(bars).instruction).to eq sentence
      end
    end
  end
end
