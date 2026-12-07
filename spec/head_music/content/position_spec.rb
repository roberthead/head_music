require "spec_helper"

describe HeadMusic::Content::Position do
  # rubocop:disable RSpec/MultipleMemoizedHelpers
  subject(:position) { described_class.new(flow, bar_number, count, tick) }

  let(:flow) { HeadMusic::Content::Flow.new }
  let(:bar_number) { 3 }
  let(:count) { 2 }
  let(:tick) { 480 }

  its(:flow) { is_expected.to eq flow }
  its(:bar_number) { is_expected.to eq 3 }
  its(:count) { is_expected.to eq 2 }
  its(:tick) { is_expected.to eq 480 }
  its(:to_s) { is_expected.to eq "3:2:480" }
  its(:inspect) { is_expected.to eq "#<HeadMusic::Content::Position 3:2:480>" }
  its(:start_of_next_bar) { is_expected.to eq "4:1:000" }

  context "when there are a small number of ticks" do
    let(:tick) { 60 }

    its(:code) { is_expected.to eq "3:2:060" }
  end

  context "when there are no ticks" do
    let(:tick) { 0 }

    its(:code) { is_expected.to eq "3:2:000" }
  end

  describe ".get" do
    it "builds a position in the flow from a code" do
      expect(described_class.get(flow, "3:2:000")).to have_attributes(flow: flow, to_s: "3:2:000")
    end

    it "keeps a position as given, even of another flow" do
      expect(described_class.get(HeadMusic::Content::Flow.new, position)).to be position
    end
  end

  describe ".for_flow" do
    it "builds a position in the flow from a code" do
      expect(described_class.for_flow(flow, "3:2:000").to_s).to eq "3:2:000"
    end

    it "keeps a position of the flow" do
      expect(described_class.for_flow(flow, position)).to be position
    end

    it "refuses a position of another flow" do
      expect { described_class.for_flow(HeadMusic::Content::Flow.new, position) }
        .to raise_error(ArgumentError, "position belongs to a different flow")
    end
  end

  describe "#strength" do
    context "for the downbeat" do
      let(:count) { 1 }
      let(:tick) { 0 }

      its(:strength) { is_expected.to eq 100 }
      it { is_expected.to be_strong }
      it { is_expected.not_to be_weak }
    end

    context "for the middle beat" do
      let(:count) { 3 }
      let(:tick) { 0 }

      its(:strength) { is_expected.to eq 80 }
      it { is_expected.to be_strong }
      it { is_expected.not_to be_weak }
    end

    context "for an off-beat" do
      let(:count) { 4 }
      let(:tick) { 0 }

      its(:strength) { is_expected.to eq 60 }
      it { is_expected.not_to be_strong }
      it { is_expected.to be_weak }
    end

    context "for an eighth division" do
      let(:count) { 1 }
      let(:tick) { HeadMusic::Rudiment::RhythmicUnit.get(:eighth).ticks }

      its(:strength) { is_expected.to eq 40 }
      it { is_expected.not_to be_strong }
      it { is_expected.to be_weak }
    end

    context "for a sixteenth division" do
      let(:count) { 1 }
      let(:tick) { HeadMusic::Rudiment::RhythmicUnit.get("thirty-second").ticks }

      its(:strength) { is_expected.to eq 20 }
      it { is_expected.not_to be_strong }
      it { is_expected.to be_weak }
    end
  end

  describe "#downbeat?" do
    it "is beat one of a bar only" do
      expect(%w[2:1:000 1:3:000 2:1:001].map { |code| flow.position(code).downbeat? }).to eq [true, false, false]
    end
  end

  describe "#strong_beats_in_bar and #next_strong_beat" do
    def beats(meter, codes)
      flow = HeadMusic::Content::Flow.new(meter: meter)
      codes.map { |code| yield(flow.position(code)) }
    end

    it "finds beats one and three of 4/4, then the next downbeat" do
      expect(described_class.new(flow, 1, 2, 0).strong_beats_in_bar.map(&:to_s)).to eq %w[1:1:000 1:3:000]
      expect(beats("4/4", %w[1:1:000 1:2:000 1:3:000 1:4:000]) { |beat| beat.next_strong_beat.to_s })
        .to eq %w[1:3:000 1:3:000 2:1:000 2:1:000]
    end

    it "counts both beats of 2/2 strong" do
      expect(beats("2/2", %w[1:1:000 1:2:000], &:strong?)).to eq [true, true]
    end

    it "counts only beat one of 3/2 strong, so the next strong beat is in the next bar" do
      expect(beats("3/2", %w[1:1:000 1:2:000 1:3:000], &:strong?)).to eq [true, false, false]
      expect(beats("3/2", %w[1:1:000]) { |beat| beat.next_strong_beat.to_s }).to eq %w[2:1:000]
    end
  end

  describe "value rollover" do
    context "when in 4/4" do
      context "given too many ticks" do
        let(:bar_number) { 3 }
        let(:count) { 2 }
        let(:tick) { 1000 }

        it "rolls over to the next count" do
          expect(position).to eq described_class.new(flow, 3, 3, 40)
        end
      end

      context "given exactly one beat worth of ticks" do
        let(:bar_number) { 3 }
        let(:count) { 2 }
        let(:tick) { 960 }

        it "rolls over to the next count" do
          expect(position).to eq "3:3:000"
        end
      end

      context "given too many counts" do
        let(:bar_number) { 3 }
        let(:count) { 9 }
        let(:tick) { 0 }

        it "rolls over to a subsequent bar" do
          expect(position).to eq described_class.new(flow, "5:1:0")
        end
      end
    end

    context "when in 6/8" do
      let(:flow) { HeadMusic::Content::Flow.new(meter: "6/8") }

      context "given too many ticks" do
        let(:bar_number) { 3 }
        let(:count) { 4 }
        let(:tick) { 720 }

        specify { expect(flow.meter).to eq "6/8" }
        specify { expect(position.meter).to eq "6/8" }
        specify { expect(position).to eq described_class.new(flow, 3, 5, 240) }
      end

      context "given too many counts" do
        let(:bar_number) { 3 }
        let(:count) { 9 }
        let(:tick) { 0 }

        it "rolls over to a subsequent bar" do
          expect(position).to eq described_class.new(flow, "4:3:0")
        end
      end
    end
  end

  describe "addition" do
    context "when adding a rhythmic unit within a bar" do
      let(:expected_position) { described_class.new(flow, bar_number, count + 1, tick) }

      specify { expect(position + HeadMusic::Rudiment::RhythmicUnit.get(:quarter)).to eq expected_position }
    end

    context "when adding a rhythmic unit across a bar" do
      let(:expected_position) { described_class.new(flow, bar_number + 1, count, tick) }

      specify { expect(position + HeadMusic::Rudiment::RhythmicUnit.get(:whole)).to eq expected_position }
    end

    context "when adding a rhythmic value within a bar" do
      let(:expected_position) { described_class.new(flow, "3.4.480") }

      specify { expect(position + HeadMusic::Rudiment::RhythmicValue.new(:half)).to eq expected_position }
    end

    context "when adding a rhythmic value across a bar" do
      let(:expected_position) { described_class.new(flow, "4.1.480") }

      specify { expect(HeadMusic::Rudiment::RhythmicValue.new(:half, dots: 1).relative_value).to eq 0.75 }
      specify { expect(HeadMusic::Rudiment::RhythmicValue.new(:half, dots: 1).ticks).to eq 960 * 3 }

      specify { expect(position + HeadMusic::Rudiment::RhythmicValue.new(:half, dots: 1)).to eq expected_position }
    end

    context "when adding a rhythmic value by name" do
      let(:expected_position) { described_class.new(flow, "4.1.480") }

      specify { expect(position + "dotted half").to eq expected_position }
    end

    context "when adding a value finer than a tick" do
      let(:downbeat) { described_class.new(flow, 1, 1, 0) }

      it "carries a dotted 256th's half tick into subticks" do
        expect((downbeat + HeadMusic::Rudiment::RhythmicValue.get("dotted two hundred fifty-sixth")).to_s).to eq "1:1:022:120"
      end

      it "keeps every subtick of a 9:8 eighth" do
        expect((downbeat + HeadMusic::Rudiment::RhythmicValue.get(:eighth, tuplet: "9:8")).to_s).to eq "1:1:426:160"
      end
    end

    context "when the subticks carry across a bar in 6/8" do
      let(:flow) { HeadMusic::Content::Flow.new(meter: "6/8") }

      it "carries subticks into ticks, counts, and the bar" do
        position = described_class.new(flow, 1, 6, 470)
        expect((position + HeadMusic::Rudiment::RhythmicValue.get("dotted two hundred fifty-sixth")).to_s).to eq "2:1:012:120"
      end
    end
  end

  describe "#advance" do
    it "moves a number of subticks, carrying them" do
      expect(position.advance(subticks: 240 * 480 + 7).to_s).to eq "3:3:000:007"
    end
  end

  describe "#ending_bar_number" do
    it "is the position's own bar within the bar" do
      expect(described_class.new(flow, 3, 2, 0).ending_bar_number).to eq 3
    end

    it "is the bar before at a barline" do
      expect(described_class.new(flow, 3, 1, 0).ending_bar_number).to eq 2
    end

    it "is the position's own bar a subtick past the barline" do
      expect(described_class.new(flow, 3, 1, 0, 1).ending_bar_number).to eq 3
    end
  end

  describe "comparison" do
    context "when the bars are unequal" do
      let(:bar_one_beat_four) { described_class.new(flow, 1, 4, tick) }
      let(:bar_two_beat_one) { described_class.new(flow, 2, 1, tick) }

      specify { expect(bar_one_beat_four).to be < bar_two_beat_one }
      specify { expect([bar_two_beat_one, bar_one_beat_four].sort).to eq [bar_one_beat_four, bar_two_beat_one] }
    end

    context "when the bars are equal" do
      context "when the counts are unequal" do
        let(:beat_three) { described_class.new(flow, bar_number, 3, 0) }
        let(:beat_two_and_some) { described_class.new(flow, bar_number, 2, 120) }

        specify { expect(beat_three).to be > beat_two_and_some }
        specify { expect([beat_three, beat_two_and_some].sort).to eq [beat_two_and_some, beat_three] }
      end

      context "when the counts are equal and the ticks are unequal" do
        let(:count_zero) { described_class.new(flow, bar_number, count, 0) }
        let(:count_120) { described_class.new(flow, bar_number, count, 120) }

        specify { expect(count_zero).to be < count_120 }
        specify { expect([count_120, count_zero].sort).to eq [count_zero, count_120] }
      end

      context "when the counts are equal and the ticks are equal" do
        let(:a_position) { described_class.new(flow, bar_number, count, tick) }
        let(:the_same_tick) { described_class.new(flow, bar_number, count, tick) }

        specify { expect(a_position).to eq the_same_tick }
      end
    end
  end

  describe "#within_voice_event?" do
    let!(:voice_event) do
      HeadMusic::Content::RestEvent.new(flow.add_voice, "3:2:000", :quarter)
    end

    context "when the position is before the start of the voice event" do
      subject(:position) { described_class.new(flow, 3, 1, 0) }

      it { is_expected.not_to be_within_voice_event(voice_event) }
    end

    context "when the position is at the start of the voice event" do
      subject(:position) { described_class.new(flow, 3, 2, 0) }

      it { is_expected.to be_within_voice_event(voice_event) }
    end

    context "when the position is with the voice event" do
      subject(:position) { described_class.new(flow, 3, 2, 240) }

      it { is_expected.to be_within_voice_event(voice_event) }
    end

    context "when at the end of the voice event" do
      subject(:position) { described_class.new(flow, 3, 3, 0) }

      it { is_expected.not_to be_within_voice_event(voice_event) }
    end

    context "when after the end of the voice event" do
      subject(:position) { described_class.new(flow, 3, 4, 0) }

      it { is_expected.not_to be_within_voice_event(voice_event) }
    end
  end
  # rubocop:enable RSpec/MultipleMemoizedHelpers

  describe "subticks" do
    let(:flow) { HeadMusic::Content::Flow.new }

    it "parses all four components" do
      expect(flow.position("2:3:480:120").to_a).to eq [2, 3, 480, 120]
    end

    it "omits them from the code when there are none" do
      expect(flow.position("2:3:480").code).to eq "2:3:480"
    end

    it "emits them when there are some" do
      expect(flow.position("2:3:480:120").code).to eq "2:3:480:120"
    end

    it "carries a full tick of them into a tick" do
      expect(flow.position(1, 1, 0, 240).to_a).to eq [1, 1, 1, 0]
    end
  end

  describe "immutability" do
    let(:flow) { HeadMusic::Content::Flow.new }

    it "is frozen" do
      expect(flow.position("1:1")).to be_frozen
    end

    it "does not expose the value it wraps" do
      expect(flow.position("1:1")).not_to respond_to :value
    end
  end

  describe "equality" do
    let(:flow) { HeadMusic::Content::Flow.new }
    let(:other_flow) { HeadMusic::Content::Flow.new(name: "Another") }

    it "serves as a hash key" do
      expect({flow.position("2:3:480") => :note}[flow.position("2:3:480")]).to eq :note
    end

    it "distinguishes positions differing in any component" do
      expect(flow.position("2:3:480")).not_to eql flow.position("2:3:481")
    end

    # Positions in different flows have always compared equal here, and
    # Voice#voice_event_at guards with exactly that comparison.
    it "ignores the flow" do
      expect(flow.position("2:3:480")).to eq other_flow.position("2:3:480")
    end
  end

  describe "normalizing across a meter change" do
    let(:flow) do
      HeadMusic::Content::Flow.new(meter: "4/4").tap { |flow| flow.change_meter(2, "3/4") }
    end

    # Ten quarter notes from 1:1 fill four counts of bar 1 and three each of
    # bars 2 and 3, landing on the downbeat of bar 4 -- which a single divmod
    # over one meter would put at 3:3 instead.
    it "spends each crossed bar at that bar's own count" do
      expect(flow.position(1, 1, 960 * 10).code).to eq "4:1:000"
    end

    # The tick carry was done under the origin bar's count unit. Landing in a
    # bar whose count is an eighth, a leftover half-count of ticks is a whole
    # count there, so the position is carried again under that bar's meter.
    context "when the destination bar has a different count unit" do
      let(:flow) do
        HeadMusic::Content::Flow.new(meter: "4/4").tap { |flow| flow.change_meter(2, "6/8") }
      end

      it "respells the leftover ticks in the destination bar's counts" do
        expect((flow.position("1:4:480") + :quarter).code).to eq "2:2:000"
      end

      it "gives one instant one spelling, so equality and hashing agree" do
        rolled = flow.position("1:4:480") + :quarter
        expect([rolled == flow.position("2:2"), rolled.hash == flow.position("2:2").hash]).to eq [true, true]
      end

      it "merges a voice event rolled into the bar with one authored there" do
        voice = flow.add_voice
        voice.place("1:4:480", :quarter, "F4")
        voice.place(voice.next_position, :eighth, "G4")
        voice.place(flow.position("2:2"), :eighth, "A4")
        expect(voice.voice_events.map { |voice_event| voice_event.position.code }).to eq %w[1:4:480 2:2:000]
      end
    end

    it "leaves a position within the opening bar alone" do
      expect(flow.position(1, 1, 960 * 2).code).to eq "1:3:000"
    end

    # Whole counts carried past the origin bar are its counts, not the next
    # bar's: six eighths of 6/8 are a dotted half, and the three quarters
    # left over are a half and a quarter of 2/2.
    context "when whole counts cross into a bar with a different count unit" do
      let(:flow) do
        HeadMusic::Content::Flow.new(meter: "6/8").tap { |flow| flow.change_meter(2, "2/2") }
      end

      it "spends the leftover counts as time in the destination bar" do
        expect((flow.position("1:1") + HeadMusic::Rudiment::RhythmicDuration.get("dotted half tied to dotted half")).code).to eq "2:2:960"
      end

      it "ends a note held across the change where the time says" do
        voice_event = flow.add_voice.place("1:1", "dotted half tied to dotted half", "C4")
        expect(voice_event.next_position.code).to eq "2:2:960"
      end

      it "carries the other way, from halves into eighths" do
        halves = HeadMusic::Content::Flow.new(meter: "2/2").tap { |flow| flow.change_meter(2, "6/8") }
        expect((halves.position("1:2") + :whole).code).to eq "2:5:000"
      end
    end
  end

  describe "#offset_in_bar" do
    it "counts subticks" do
      expect(flow.position("1:1:000:120").offset_in_bar).to eq Rational(1, 7680)
    end

    it "measures a compound bar in its own count unit" do
      expect(HeadMusic::Content::Flow.new(meter: "6/8").position("2:6:240").offset_in_bar).to eq Rational(11, 16)
    end
  end
end
