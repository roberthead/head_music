require "spec_helper"

describe HeadMusic::Analysis::Sequence do
  def flow_for(body, meter: "3/4")
    HeadMusic::Notation::ABC.parse("X:1\nM:#{meter}\nL:1/4\nK:C\n#{body}\n")
  end

  let(:flow) { flow_for("V:upper\ne g f|d f e|c e d|B3|c3|]\nV:lower\nC3|B,3|A,3|G,3|C3|]") }
  let(:upper) { flow.voices.first }
  let(:lower) { flow.voices.last }
  let(:sequence) { HeadMusic::Analysis::SequenceFinder.new(flow).in(upper).first }

  it "names its voice" do
    expect(sequence.voice).to eq upper
  end

  it "holds its statements, the model first" do
    expect([sequence.model, sequence.restatements]).to eq [sequence.statements.first, sequence.statements.drop(1)]
  end

  it "holds every statement's notes" do
    expect([sequence.notes, sequence.model_length, sequence.statement_count]).to eq [upper.notes.first(9), 3, 3]
  end

  it "is frozen, with its statements and companions" do
    expect([sequence, sequence.statements, sequence.companions]).to all be_frozen
  end

  it "measures the offset in whole notes" do
    expect(sequence.offset).to eq HeadMusic::Rudiment::RhythmicDuration.get("dotted half").fraction
  end

  it "measures the offset in bars of the model's meter" do
    expect(sequence.offset_in_bars).to eq 1
  end

  it "measures an offset of one bar of common time as a whole note" do
    found = HeadMusic::Analysis::SequenceFinder.new(flow_for("e g f e|d f e d|c4|]", meter: "4/4")).sequences.first
    expect(found.offset).to eq HeadMusic::Rudiment::RhythmicDuration.get("whole").fraction
  end

  it "names the step, its direction, and its signed size" do
    expect([sequence.step.name, sequence.step_direction, sequence.steps]).to eq ["major second", :descending, -1]
  end

  it "takes the mean of the restatements' shares" do
    expect([sequence.interval_match, sequence.duration_match, sequence.match, sequence.exact_match]).to eq [1.0, 1.0, 1.0, 0.5]
  end

  it "is free when a restatement changes the size of an interval" do
    expect([sequence.real?, sequence.kind]).to eq [false, :free]
  end

  it "answers to an imitation's names" do
    expect([sequence.delay, sequence.delay_in_bars, sequence.transposition, sequence.transposition_direction, sequence.unchanged?])
      .to eq [sequence.offset, sequence.offset_in_bars, sequence.step, sequence.step_direction, true]
  end

  it "lists its voice and the voices that move with it" do
    expect([sequence.voices, sequence.companions.map(&:voice)]).to eq [[upper, lower], [lower]]
  end

  it "copies itself with other companions" do
    alone = sequence.with_companions([])
    expect([alone.melodic?, alone.statements, sequence.contrapuntal?]).to eq [true, sequence.statements, true]
  end

  it "describes itself in a line" do
    expect(sequence.to_s).to eq "1:1:000 to 4:1:000: 3 statements of 3 notes, offset 3/4, major second descending, free, match 1.00"
  end

  context "with a raised leading tone in a minor key" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:3/4\nL:1/4\nK:Am\nc e d|B d c|A c B|^G3|A3|]\n") }

    it "stays in the key while it keeps to the signature" do
      expect(sequence).to be_in_key
    end

    it "leaves the key when it takes in the raised note" do
      raised = HeadMusic::Notation::ABC.parse("X:1\nM:3/4\nL:1/4\nK:Am\nc e d|B d c|A c B|^G B A|A3|]\n")
      expect(HeadMusic::Analysis::SequenceFinder.new(raised).sequences.first).not_to be_in_key
    end
  end
end
