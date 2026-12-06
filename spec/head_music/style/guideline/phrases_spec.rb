require "spec_helper"

describe HeadMusic::Style::Guideline::Phrases do
  subject(:phrases) { described_class.new(notes) }

  let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nc d z e|f g a2|]\n") }
  let(:notes) { flow.voices.first.notes }

  it "reads each voice's phrases once when asked by voice" do
    by_voice = described_class.by_voice
    voice = flow.voices.first
    read = by_voice[voice]
    expect(read.following(notes[0])).to be notes[1]
    expect(by_voice.fetch(voice)).to be read
  end

  it "lists its phrases in order" do
    expect(phrases.to_a).to eq [notes[0, 2], notes[2..]]
  end

  it "cuts the line at a rest" do
    expect(phrases.phrase_of(notes[1])).to eq notes[0, 2]
    expect(phrases.phrase_of(notes[2])).to eq notes[2..]
  end

  it "gives a note the neighbors of its phrase" do
    expect(phrases.preceding(notes[3])).to be notes[2]
    expect(phrases.following(notes[3])).to be notes[4]
  end

  it "gives no neighbor across a rest" do
    expect(phrases.following(notes[1])).to be_nil
    expect(phrases.preceding(notes[2])).to be_nil
  end

  it "gives no neighbor past either end of the line" do
    expect(phrases.preceding(notes.first)).to be_nil
    expect(phrases.following(notes.last)).to be_nil
  end
end
