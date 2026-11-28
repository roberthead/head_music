require "spec_helper"

describe HeadMusic::Style::Guideline::VoiceContext do
  subject(:context) { host_class.new(flow.voices.first) }

  let(:host_class) do
    Class.new do
      include HeadMusic::Style::Guideline::VoiceContext

      public :downbeat_position?, :strong_beat_position?, :bar_downbeats, :next_strong_beat, :restruck_on_stronger_beat?
      public :higher_voices, :lower_voices, :bass_voice?

      attr_reader :voice

      delegate :highest_pitch, :lowest_pitch, to: :voice

      def initialize(voice)
        @voice = voice
      end
    end
  end

  def flow_for(meter:, upper:, lower:)
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:#{meter}
      L:1/4
      K:Ddor
      V:upper
      #{upper}
      V:lower
      #{lower}
    ABC
  end

  def position(flow, code)
    HeadMusic::Content::Position.new(flow, code)
  end

  context "with 4/4 against a lower voice that moves within the bar" do
    let(:flow) { flow_for(meter: "4/4", upper: "a4|f4|]", lower: "D2 F2|A, B, C D|]") }

    it "finds the downbeat on beat one only, not where the other voice attacks" do
      expect(context.downbeat_position?(position(flow, "2:1:000"))).to be true
      expect(context.downbeat_position?(position(flow, "1:3:000"))).to be false
    end

    it "counts beats one and three as strong" do
      expect(%w[2:1:000 2:2:000 2:3:000 2:4:000].map { |code| context.strong_beat_position?(position(flow, code)) })
        .to eq [true, false, true, false]
    end

    it "finds the next strong beat later in the bar, or else the next downbeat" do
      expect(%w[1:1:000 1:2:000 1:3:000 1:4:000].map { |code| context.next_strong_beat(position(flow, code)).to_s })
        .to eq %w[1:3:000 1:3:000 2:1:000 2:1:000]
    end

    it "walks one downbeat per bar across the passage" do
      expect(context.bar_downbeats.map(&:to_s)).to eq %w[1:1:000 2:1:000]
    end
  end

  context "with 2/2" do
    let(:flow) { flow_for(meter: "2/2", upper: "a4|f4|]", lower: "D4|F4|]") }

    it "counts both beats strong, as beats one and three are in 4/4" do
      expect(%w[1:1:000 1:2:000].map { |code| context.strong_beat_position?(position(flow, code)) }).to eq [true, true]
    end
  end

  context "with 3/2" do
    let(:flow) { flow_for(meter: "3/2", upper: "a6|f6|]", lower: "D2 E2 F2|G6|]") }

    it "counts only beat one strong" do
      expect(%w[1:1:000 1:2:000 1:3:000].map { |code| context.strong_beat_position?(position(flow, code)) })
        .to eq [true, false, false]
    end

    it "finds the next strong beat in the next bar" do
      expect(context.next_strong_beat(position(flow, "1:1:000")).to_s).to eq "2:1:000"
    end

    it "finds the downbeat on beat one" do
      expect(context.downbeat_position?(position(flow, "1:2:000"))).to be false
      expect(context.downbeat_position?(position(flow, "2:1:000"))).to be true
    end
  end

  context "with a staggered entry" do
    let(:flow) { flow_for(meter: "4/4", upper: "z4|a4|f4|]", lower: "D4|F4|E4|]") }

    it "walks the downbeats from the first entry of either voice" do
      expect(context.bar_downbeats.map(&:to_s)).to eq %w[1:1:000 2:1:000 3:1:000]
    end
  end

  context "with no other voice" do
    let(:flow) do
      HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:Ddor\nD2 F2|A4|]\n")
    end

    it "still reads the downbeat from the meter" do
      expect(context.downbeat_position?(position(flow, "2:1:000"))).to be true
      expect(context.downbeat_position?(position(flow, "1:3:000"))).to be false
    end
  end

  describe "#restruck_on_stronger_beat?" do
    let(:flow) { flow_for(meter: "4/4", upper: "e2 f2|f2 f e|d4|]", lower: "D4|D4|D4|]") }
    let(:upper_notes) { flow.voices.first.notes }

    it "finds a pitch struck again on a stronger beat" do
      expect(context.restruck_on_stronger_beat?(upper_notes[2])).to be true
    end

    it "ignores a pitch struck again on a weaker beat" do
      expect(context.restruck_on_stronger_beat?(upper_notes[3])).to be false
    end

    it "ignores a note that moved" do
      expect(context.restruck_on_stronger_beat?(upper_notes[1])).to be false
    end

    it "ignores the first note" do
      expect(context.restruck_on_stronger_beat?(upper_notes[0])).to be false
    end
  end

  # Which voice is lower is read from where the two mostly sit, wherever
  # either attacks while both sound, and not from their extremes.
  describe "#higher_voices and #lower_voices" do
    def roles(voices)
      voices.map { |part| part.role.to_s }
    end

    context "with an upper voice that dips under the lower for half a bar" do
      let(:flow) { flow_for(meter: "4/4", upper: "a4|B,2 a2|a4|]", lower: "D4|F4|D4|]") }

      it "keeps the lower voice below it" do
        expect([roles(context.lower_voices), roles(context.higher_voices)]).to eq [["lower"], []]
      end

      it "is not the bass" do
        expect(context.bass_voice?).to be false
      end
    end

    context "with as many attacks above as below" do
      let(:flow) { flow_for(meter: "4/4", upper: "C4|a4|]", lower: "D4|F4|]") }

      it "takes the placement heard first" do
        expect([roles(context.lower_voices), roles(context.higher_voices)]).to eq [[], ["lower"]]
      end
    end

    context "with voices that never sound together" do
      let(:flow) { flow_for(meter: "4/4", upper: "a4|z4|]", lower: "z4|D4|]") }

      it "falls back to their extremes for the voice below" do
        expect(roles(context.lower_voices)).to eq ["lower"]
      end

      it "falls back to their extremes for the voice above" do
        expect(roles(host_class.new(flow.voices.last).higher_voices)).to eq ["upper"]
      end
    end

    context "with voices in unison until the last bar" do
      let(:flow) { flow_for(meter: "4/4", upper: "D4|F4|a4|]", lower: "D4|F4|D4|]") }

      it "reads the placement from where they part" do
        expect(roles(context.lower_voices)).to eq ["lower"]
      end
    end

    context "with voices in unison throughout" do
      let(:flow) { flow_for(meter: "4/4", upper: "D4|F4|]", lower: "D4|F4|]") }

      it "places neither above the other" do
        expect([context.lower_voices, context.higher_voices]).to eq [[], []]
      end
    end

    context "with three voices, the middle one dipping under the lowest for a bar" do
      subject(:context) { host_class.new(flow.voices[1]) }

      let(:flow) do
        HeadMusic::Notation::ABC.parse(<<~ABC)
          X:1
          M:4/4
          L:1/4
          K:Ddor
          V:upper
          a4|a4|a4|]
          V:middle
          A4|C,4|A4|]
          V:lower
          D4|D4|D4|]
        ABC
      end

      it "reads each other voice against the middle one" do
        expect([roles(context.higher_voices), roles(context.lower_voices)]).to eq [["upper"], ["lower"]]
      end
    end
  end
end
