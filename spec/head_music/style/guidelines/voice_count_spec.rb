require "spec_helper"

describe HeadMusic::Style::Guidelines::VoiceCount do
  let(:item) { described_class.with(3) }

  def assessment(flow)
    item.assess_flow(flow, :gate, voices: flow.voices)
  end

  it "is judged for the flow" do
    expect(described_class.scope).to eq :flow
  end

  it "passes a flow with the number of voices" do
    expect(assessment(chord_flow("e|d|e|]", "G|G|G|]", "C|B,|C|]"))).to be_adherent
  end

  it "fails a flow with fewer, outright" do
    expect(assessment(chord_flow("e|d|e|]", "C|B,|C|]")).fitness).to eq 0
  end

  it "fails a flow with more" do
    expect(assessment(chord_flow("e|d|e|]", "G|G|G|]", "E|D|E|]", "C|B,|C|]")).fitness).to eq 0
  end

  it "does not count a voice that never sounds" do
    expect(assessment(chord_flow("e|d|e|]", "z|z|z|]", "C|B,|C|]")).fitness).to eq 0
  end

  it "marks every note of the flow" do
    expect(assessment(chord_flow("e|d|e|]", "C|B,|C|]")).marks.first.voice_events.length).to eq 6
  end

  it "fails a flow in which nothing sounds" do
    expect(assessment(chord_flow("z|z|]", "z|z|]")).fitness).to eq 0
  end

  it "shows the failure to each voice asked on its own" do
    flow = chord_flow("e|d|e|]", "C|B,|C|]")
    expect(flow.voices.map { |voice| item.assess(voice, :gate).fitness }).to eq [0, 0]
  end

  it "names the count in its sentence" do
    expect(described_class.template_values(item.config)).to include(count: 3)
  end
end
