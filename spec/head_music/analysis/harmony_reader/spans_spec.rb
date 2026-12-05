require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Spans do
  subject(:spans) { described_class.new(flow) }

  let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:upper\nc2 z d|e4|]\nV:lower\nC4|z2 C2|]\n") }
  let(:upper) { flow.voices.first }
  let(:lower) { flow.voices.last }

  it "lists every note, and no rest" do
    expect(spans.notes).to match_array upper.notes + lower.notes
  end

  it "knows where each note begins and ends, in whole notes from the start" do
    expect(upper.notes.map { |note| [spans.onset_of(note), spans.finish_of(note)] })
      .to eq [[0, Rational(1, 2)], [Rational(3, 4), 1], [1, 2]]
  end

  it "knows where the last note ends" do
    expect(spans.finish).to eq 2
  end

  it "knows where each bar starts" do
    expect(spans.bar_starts).to eq [[1, 0], [2, 1]]
  end

  it "has no span for a grace note" do
    upper.notes.first.add_grace_note("D5", :eighth)
    expect(spans.notes.length).to eq 5
  end

  it "narrows to the voices it is given" do
    narrowed = described_class.new(flow, voices: [lower])
    expect([narrowed.notes, narrowed.finish]).to eq [lower.notes, 2]
  end

  it "has no bars when nothing sounds" do
    silent = [described_class.new(HeadMusic::Content::Flow.new), described_class.new(flow, voices: [])]
    expect(silent.map { |spans| [spans.notes, spans.bar_starts] }).to all eq [[], []]
  end
end
