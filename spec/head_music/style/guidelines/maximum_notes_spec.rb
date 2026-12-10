require "spec_helper"

describe HeadMusic::Style::Guidelines::MaximumNotes do
  subject(:guideline) { assess(described_class, voice, maximum: maximum) }

  let(:flow) { HeadMusic::Content::Flow.new(key_signature: "D dorian") }
  let(:voice) { HeadMusic::Content::Voice.new(flow: flow, role: "Cantus Firmus") }
  let(:maximum) { 5 }

  context "with more than the configured maximum" do
    before do
      %w[D E F G A B].each.with_index(1) { |pitch, bar| voice.place("#{bar}:1", :whole, pitch) }
    end

    its(:fitness) { is_expected.to be < 1 }
    its(:fitness) { is_expected.to be > 0 }
    its(:marks_count) { is_expected.to eq 1 }
    its(:first_mark_code) { is_expected.to eq "6:1:000 to 7:1:000" }
    its(:message) { is_expected.to eq "Write up to five notes." }

    it "scores the overage rate of one note beyond the maximum among six" do
      expect(guideline.fitness).to be_within(1e-9).of(HeadMusic::PENALTY_FACTOR**(1.0 / 6))
    end
  end

  describe "rate invariance" do
    context "with two overage notes among twelve" do
      let(:maximum) { 10 }

      before do
        %w[D4 E4 F4 G4 A4 B4 C5 D5 E5 F5 G5 A5].each.with_index(1) do |pitch, bar|
          voice.place("#{bar}:1", :whole, pitch)
        end
      end

      its(:marks_count) { is_expected.to eq 2 }

      it "scores the same rate as one overage note among six" do
        expect(guideline.fitness).to be_within(1e-9).of(HeadMusic::PENALTY_FACTOR**(1.0 / 6))
      end
    end
  end

  context "with exactly the configured maximum" do
    before do
      %w[D E F G A].each.with_index(1) { |pitch, bar| voice.place("#{bar}:1", :whole, pitch) }
    end

    it { is_expected.to be_adherent }
  end

  describe ".with" do
    subject(:configured) { described_class.with(14) }

    it { is_expected.to be_a HeadMusic::Style::GuideItem }
    its(:guideline) { is_expected.to eq described_class }
    its(:config) { is_expected.to eq(maximum: 14) }

    it "builds a guide item that reports the configured maximum" do
      expect(configured.violation_preview).to eq "Write up to fourteen notes."
    end

    it "takes the maximum it was handed over one slipped in among the options" do
      expect(described_class.with(14, maximum: "x").config).to eq(maximum: 14)
    end

    it "refuses an item built around the factory" do
      expect { HeadMusic::Style::GuideItem.new(described_class, {maximum: 0}) }.to raise_error(ArgumentError, /positive whole number/)
    end

    it "refuses an item built with no maximum at all" do
      expect { HeadMusic::Style::GuideItem.wrap(described_class) }.to raise_error(ArgumentError, /positive whole number, not nil/)
    end

    ["14", 0, -1, 2.5, nil].each do |bound|
      it "refuses #{bound.inspect} as a maximum" do
        expect { described_class.with(bound) }.to raise_error(ArgumentError, /MaximumNotes takes a positive whole number, not #{Regexp.escape(bound.inspect)}/)
      end
    end
  end
end
