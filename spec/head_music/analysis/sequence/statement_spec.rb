require "spec_helper"

describe HeadMusic::Analysis::Sequence::Statement do
  def statements_in(body, unit: "1/4")
    flow = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:#{unit}\nK:C\n#{body}\n")
    HeadMusic::Analysis::SequenceFinder.new(flow).sequences.first.statements
  end

  let(:statements) { statements_in("d f e d|e g f e|f a g f|c4|]") }
  let(:model) { statements.first }

  it "holds its notes and where they lie" do
    expect([model.notes.map { |note| note.pitch.to_s }, model.position.to_s, model.end_position.to_s]).to eq [%w[D5 F5 E5 D5], "1:1:000", "2:1:000"]
  end

  it "numbers its notes in the voice" do
    expect(statements.map { |statement| [statement.index, statement.end_index, statement.length] }).to eq [[0, 3, 4], [4, 7, 4], [8, 11, 4]]
  end

  it "is frozen" do
    expect(statements).to all be_frozen
  end

  it "knows the model from the restatements" do
    expect(statements.map(&:model?)).to eq [true, false, false]
  end

  it "names the transposition from the statement before, nil for the model" do
    expect(statements.map { |statement| statement.transposition&.name }).to eq [nil, "major second", "minor second"]
  end

  it "names the direction and the signed steps, nil for the model" do
    expect(statements.map { |statement| [statement.transposition_direction, statement.steps] }).to eq [[nil, nil], [:ascending, 1], [:ascending, 1]]
  end

  it "measures the time from the statement before, nil for the model" do
    expect(statements.map { |statement| [statement.offset, statement.offset_in_bars] }).to eq [[nil, nil], [1, 1], [1, 1]]
  end

  it "matches the model in full" do
    expect(statements.map { |statement| [statement.interval_match, statement.duration_match, statement.match] }).to all eq [1.0, 1.0, 1.0]
  end

  it "is exact where it keeps the model's semitones" do
    exact = statements_in("c d e c|d e ^f d|e ^f g e|c4|]").map { |statement| [statement.exact?, statement.exact_match] }
    expect(exact).to eq [[true, 1.0], [true, 1.0], [false, 1 / 3.0]]
  end

  context "when cut short" do
    let(:statements) { statements_in("c e d c|d f e d|e g d2|c4|]") }
    let(:last) { statements.last }

    it "is not complete" do
      expect(statements.map { |statement| [statement.complete?, statement.cut_short?] }).to eq [[true, false], [true, false], [false, true]]
    end

    it "counts the moves it lacks as not kept" do
      expect([last.interval_match, last.duration_match, last.match]).to eq [1 / 3.0, 1 / 3.0, 1 / 3.0]
    end

    it "reads its exactness from the moves it has" do
      expect([last.exact_match, last.exact?]).to eq [0.0, false]
    end
  end

  context "with a changed rhythm" do
    let(:statements) { statements_in("c e d c B c d e|d f e d c3/2 d/2 e f|e g f e d e f g|c'8|]", unit: "1/8") }

    it "lowers the share of durations and keeps the intervals" do
      expect([statements[1].duration_match, statements[1].interval_match]).to eq [5 / 7.0, 1.0]
    end
  end
end
