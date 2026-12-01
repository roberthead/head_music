require "spec_helper"

describe HeadMusic::Style::Guideline::SequenceSettings do
  def sequence_in(body)
    flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\n#{body}\n")
    HeadMusic::Analysis::SequenceFinder.new(flow).sequences.first
  end

  let(:penalty) { HeadMusic::PENALTY_FACTOR }
  let(:three_statements) { sequence_in("e g f e|d f e d|c e d c|B4|c4|]") }
  let(:two_statements) { sequence_in("e g f e|d f e d|c2 e2|B4|c4|]") }
  let(:cut_short) { sequence_in("e g f e|d f e d|c e B2|c4|]") }
  let(:real) { sequence_in("c d e c|d e ^f d|e ^f ^g e|c4|]") }

  it "asks for three statements of any kind by default" do
    expect(described_class.new.to_h).to eq(statements: 3, offset: nil, kind: nil, transposition: nil, direction: nil)
  end

  it "normalizes what it is given" do
    settings = described_class.new(statements: 4, offset: 0.5, kind: "real", transposition: :major_second, direction: "descending")
    expect(settings.to_h).to eq(statements: 4, offset: Rational(1, 2), kind: :real, transposition: [2], direction: :descending)
  end

  it "reads a Float of bars as the fraction it stands for, as a JSON column holds a third of one" do
    expect(described_class.new(offset: 1.0 / 3).offset).to eq Rational(1, 3)
  end

  {
    "one statement" => {statements: 1},
    "a fraction of a statement" => {statements: 2.5},
    "an unknown direction" => {direction: :sideways},
    "an unknown kind" => {kind: :strict},
    "an offset of zero" => {offset: 0},
    "an unreadable interval" => {transposition: "zzz"},
    "a unison, which is repetition" => {transposition: 1},
    "an octave among the steps" => {transposition: [2, :perfect_octave]}
  }.each do |description, settings|
    it "refuses #{description}" do
      expect { described_class.new(**settings) }.to raise_error(ArgumentError, /#{settings.keys.first}:/)
    end
  end

  it "reads a number name alone as the perfect interval" do
    expect(described_class.new(transposition: [:fifth, "P4"]).transposition).to eq [4, 5]
  end

  it "takes no tonal kind, which belongs to an answer and not to a sequence" do
    expect { described_class.new(kind: :tonal) }.to raise_error(ArgumentError, "kind: :tonal is not one of real, free")
  end

  it "names the directions it accepts" do
    expect { described_class.new(direction: :sideways) }.to raise_error(ArgumentError, "direction: :sideways is not one of ascending, descending")
  end

  describe "#statements_fit" do
    it "is met by as many exact statements as asked" do
      expect(described_class.new.statements_fit(three_statements)).to eq 1
    end

    it "is met by more than asked" do
      expect(described_class.new(statements: 2).statements_fit(three_statements)).to eq 1
    end

    it "falls in proportion to the statements missing" do
      expect([described_class.new.statements_fit(two_statements), described_class.new(statements: 4).statements_fit(three_statements)]).to eq [2 / 3.0, 3 / 4.0]
    end

    it "counts a statement cut short for what it keeps" do
      expect(described_class.new.statements_fit(cut_short)).to eq (1 + 1 + 1 / 3.0) / 3
    end

    it "lets a statement cut short count in full past the number asked" do
      expect(described_class.new(statements: 2).statements_fit(cut_short)).to eq 1
    end
  end

  describe "#fit" do
    it "is the fit of the statements when nothing else is asked" do
      expect(described_class.new.fit(two_statements)).to eq 2 / 3.0
    end

    it "costs a penalty factor for the wrong direction" do
      expect([described_class.new(direction: :descending).fit(three_statements), described_class.new(direction: :ascending).fit(three_statements)]).to eq [1, penalty]
    end

    it "reads the offset in bars or as a duration" do
      fits = [1, 0.5, 2, "whole", "half"].map { |offset| described_class.new(offset: offset).fit(three_statements) }
      expect(fits).to eq [1, 0.5, 0.5, 1, 0.5]
    end

    it "scores a real sequence asked for by the share of semitones kept" do
      expect([described_class.new(kind: :real).fit(real), described_class.new(kind: :real).fit(three_statements)]).to eq [1, three_statements.exact_match]
    end

    it "permits either kind where a free one was asked" do
      expect([described_class.new(kind: :free).fit(three_statements), described_class.new(kind: :free).fit(real)]).to eq [1, 1]
    end

    it "costs a penalty factor for each step from the interval asked" do
      fits = [2, [2, 3], 3, 4].map { |transposition| described_class.new(transposition: transposition).fit(three_statements) }
      expect(fits).to eq [1, 1, penalty, penalty**2]
    end

    it "multiplies the misses" do
      expect(described_class.new(direction: :ascending, offset: 2).fit(two_statements)).to eq 2 / 3.0 * penalty * 0.5
    end
  end
end
