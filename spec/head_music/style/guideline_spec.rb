require "spec_helper"

describe HeadMusic::Style::Guideline do
  let(:voice) { HeadMusic::Content::Voice.new }

  context "when the voice is empty" do
    describe "with a maximum-notes guideline" do
      subject(:analyzer) { HeadMusic::Style::Guidelines::MaximumNotes.send(:new, voice, maximum: 14) }

      its(:first_note) { is_expected.to be_nil }
      its(:last_note) { is_expected.to be_nil }
      it { is_expected.not_to have_notes }
      it { is_expected.to be_adherent }
    end

    context "with a minimum-notes guideline" do
      subject(:analyzer) { HeadMusic::Style::Guidelines::MinimumNotes.send(:new, voice, minimum: 8) }

      it { is_expected.not_to be_adherent }
    end
  end

  context "when there are multiple marks" do
    subject(:analyzer) { HeadMusic::Style::Guidelines::Diatonic.send(:new, voice) }

    before do
      voice.place("1:1:0", :whole, "C4")
      voice.place("2:1:0", :whole, "C#4")
      voice.place("3:1:0", :whole, "D4")
      voice.place("4:1:0", :whole, "D#4")
      voice.place("5:1:0", :whole, "E4")
    end

    specify { expect(analyzer.marks.length).to eq 2 }
    specify { expect(analyzer.marks[0].start_position).to eq "2:1:0" }
    specify { expect(analyzer.marks[1].start_position).to eq "4:1:0" }
    specify { expect(analyzer.start_position).to eq "2:1:0" }
    specify { expect(analyzer.end_position).to eq "5:1:0" }
  end

  # The upper voices cross in bar 2 and meet in a unison in bar 3.
  describe "assessing a pair beside a third voice" do
    let(:pair) { "V:1\ne | c | g | f | e |]\nV:2\nc | e | g | d | c |]\n" }
    let(:slow) { "V:3\nC, | C, | C, | G,, | C, |]\n" }
    let(:fast) { "V:3\nC,/4 D,/4 E,/4 F,/4 | C,/4 D,/4 E,/4 F,/4 | C,/4 D,/4 E,/4 F,/4 | G,,/4 A,,/4 B,,/4 G,,/4 | C, |]\n" }

    def pair_marks(guideline, third)
      flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\n#{pair}#{third}")
      upper, lower = flow.voices
      guideline.send(:new, upper, companion: lower).marks.map { |mark| mark.start_position.to_s }
    end

    [HeadMusic::Style::Guidelines::AvoidCrossingVoices, HeadMusic::Style::Guidelines::NoUnisonsInMiddle].each do |guideline|
      it "counts a fault of #{guideline.name.split("::").last} once, however fast the third voice moves" do
        expect([pair_marks(guideline, slow), pair_marks(guideline, fast)]).to all(have_attributes(length: 1))
      end
    end
  end

  describe "assessing a texture item in a flow of three voices" do
    # Each pair moves in parallel perfect consonances on every downbeat.
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\nV:1\nc | d | c |]\nV:2\nF | G | F |]\nV:3\nF, | G, | F, |]\n") }
    let(:item) { HeadMusic::Style::GuideItem.new(HeadMusic::Style::Guidelines::NoParallelPerfectOnDownbeats) }
    let(:upper) { flow.voices.first }

    def pairs_marked(assessment)
      assessment.marks.map { |mark| mark.voice_events.map(&:voice).uniq.to_set }.uniq
    end

    def pair(*indexes)
      flow.voices.values_at(*indexes).to_set
    end

    it "measures every pair of voices in a flow-level assessment" do
      expect(pairs_marked(item.assess_flow(flow, :primary, voices: flow.voices)))
        .to contain_exactly(pair(0, 1), pair(0, 2), pair(1, 2))
    end

    it "measures each pair once" do
      flow_level = item.assess_flow(flow, :primary, voices: flow.voices)

      expect(flow_level.marks.map { |mark| mark.voice_events.map(&:voice).to_set }.tally.values).to eq [2, 2, 2]
    end

    it "multiplies the pairs' fitness, so it is the product of every mark" do
      flow_level = item.assess_flow(flow, :primary, voices: flow.voices)

      expect(flow_level.fitness).to be_within(1e-12).of(flow_level.marks.map(&:fitness).reduce(:*))
    end

    it "refuses an empty set of written voices" do
      expect { item.assess_flow(flow, :primary, voices: []) }.to raise_error(ArgumentError, /at least one written voice/)
    end

    it "measures the voice against each other voice in a per-voice assessment" do
      expect(pairs_marked(item.assess(upper, :primary))).to contain_exactly(pair(0, 1), pair(0, 2))
    end

    it "measures only the pairs that hold a written voice" do
      expect(pairs_marked(item.assess_flow(flow, :primary, voices: [upper]))).to contain_exactly(pair(0, 1), pair(0, 2))
    end

    # Marks the first note of the voice that asks, and nothing of its companion.
    describe "which voice of a pair asks" do
      let(:item) do
        guideline = stub_const("AskingGuideline", Class.new(described_class) {
          scope :texture

          def marks
            HeadMusic::Style::Mark.for(notes.first)
          end
        })
        HeadMusic::Style::GuideItem.new(guideline)
      end

      def askers(written)
        item.assess_flow(flow, :primary, voices: written).marks
          .map { |mark| flow.voices.index(mark.voice_events.first.voice) }.tally
      end

      it "is the written voice" do
        expect(askers([flow.voices.last])).to eq(2 => 2)
      end

      it "is the earlier voice when both are written" do
        expect(askers(flow.voices)).to eq(0 => 2, 1 => 1)
        expect(askers(flow.voices.last(2))).to eq(1 => 2, 2 => 1)
      end
    end
  end

  describe "assessing a voice item for a flow" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\nV:1\nc | d | c |]\nV:2\nF | G |]\n") }
    let(:item) { HeadMusic::Style::GuideItem.new(HeadMusic::Style::Guidelines::MinimumNotes, {minimum: 4}) }

    it "analyses each written voice and multiplies their fitness" do
      assessment = item.assess_flow(flow, :gate, voices: flow.voices)

      expect(assessment.fitness).to be_within(1e-12).of(flow.voices.map { |voice| item.assess(voice, :gate).fitness }.reduce(:*))
    end

    context "when only a later voice is marked" do
      let(:item) do
        guideline = stub_const("ShortVoiceGuideline", Class.new(described_class) {
          def marks
            HeadMusic::Style::Mark.for(notes.first) if notes.length < 3
          end

          def violation_key
            "short.#{voice.role}"
          end

          def violation_values
            {role: voice.role.to_s}
          end
        })
        HeadMusic::Style::GuideItem.new(guideline)
      end

      it "speaks for the first voice that has marks" do
        assessment = item.assess_flow(flow, :primary, voices: flow.voices)

        expect([assessment.violation_key, assessment.violation_values]).to eq ["short.2", {role: "2"}]
      end
    end
  end

  describe "a texture item for a voice alone in its flow" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\nc | d | c |]\n") }
    let(:item) { HeadMusic::Style::GuideItem.new(HeadMusic::Style::Guidelines::NoParallelPerfectOnDownbeats) }

    it "is analysed once, with no companion" do
      expect(item.assess(flow.voices.first, :primary)).to be_adherent
      expect(item.assess_flow(flow, :primary, voices: flow.voices)).to be_adherent
    end
  end

  describe "a texture item in a flow with rests and silences" do
    let(:texture_items) do
      HeadMusic::Style::Guidelines.constants.map { |name| HeadMusic::Style::Guidelines.const_get(name) }
        .select { |constant| constant.is_a?(Class) && constant < described_class && constant.texture? }
        .map { |guideline| HeadMusic::Style::GuideItem.new(guideline) }
    end

    def assess_everywhere(flow)
      texture_items.each do |item|
        item.assess_flow(flow, :primary, voices: flow.voices)
        flow.voices.each { |voice| item.assess(voice, :primary) }
      end
    end

    it "assesses three voices that each rest without raising" do
      flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\nV:1\nc | d | z | c |]\nV:2\nF | z | G | F |]\nV:3\nz | G, | F, | F, |]\n")

      expect { assess_everywhere(flow) }.not_to raise_error
    end

    it "assesses beside a silent third voice without raising" do
      flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\nV:1\nc | d | c |]\nV:2\nF | G | F |]\n")
      flow.add_voice(role: "silent")

      expect { assess_everywhere(flow) }.not_to raise_error
    end
  end
end
