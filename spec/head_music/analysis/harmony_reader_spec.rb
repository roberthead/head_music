require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader do
  def flow_for(upper, lower, key: "C", meter: "4/4")
    HeadMusic::Notation::ABC.parse("X:1\nM:#{meter}\nL:1/4\nK:#{key}\nV:upper\n#{upper}\nV:lower\n#{lower}\n")
  end

  subject(:reader) { described_class.new(flow) }

  let(:flow) { flow_for("c e g e|d z f d|e4|]", "C4|G,4|C4|]") }

  describe "the home key" do
    it "is the key the signature is written for" do
      expect(reader.home.name).to eq "C major"
    end

    it "is minor for a minor signature" do
      expect(described_class.new(flow_for("a4|]", "A,4|]", key: "Am")).home.name).to eq "A minor"
    end

    it "is the major or minor key on a mode's tonic, by its third" do
      expect(described_class.new(flow_for("d4|]", "D4|]", key: "Ddor")).home.name).to eq "D minor"
    end

    it "is the key it is given" do
      home = HeadMusic::Rudiment::Key.get("G major")
      expect(described_class.new(flow, home: home).home).to equal home
    end

    it "must be a major or minor key" do
      expect { described_class.new(flow, home: "G major").key_regions }.to raise_error ArgumentError, /home: must be a major or minor Key/
    end
  end

  it "reads a flow and nothing else" do
    expect { described_class.new(flow.voices.first) }.to raise_error ArgumentError, /expected a Flow/
  end

  describe "#harmonies" do
    it "answers one implied harmony for each beat, in order" do
      expect(reader.harmonies).to all be_a HeadMusic::Analysis::ImpliedHarmony
      expect(reader.harmonies.map { |harmony| harmony.position.to_s })
        .to eq %w[1:1:000 1:2:000 1:3:000 1:4:000 2:1:000 2:2:000 2:3:000 2:4:000 3:1:000 3:2:000 3:3:000 3:4:000]
    end

    it "gives each the notes sounding in its beat" do
      expect(reader.harmonies.first(6).map { |harmony| harmony.notes.map { |note| note.pitch.to_s } })
        .to eq [%w[C5 C4], %w[E5 C4], %w[G5 C4], %w[E5 C4], %w[D5 G3], %w[G3]]
    end

    it "answers the same harmonies each time" do
      expect(reader.harmonies).to equal reader.harmonies
    end

    it "is empty for a flow in which nothing sounds" do
      expect(described_class.new(HeadMusic::Content::Flow.new).harmonies).to eq []
    end
  end

  describe "#at" do
    it "answers the harmony of the beat a position falls in" do
      expect([reader.at("2:1"), reader.at("2:3:480"), reader.at(flow.position(3, 4, 0))])
        .to eq [reader.harmonies[4], reader.harmonies[6], reader.harmonies[11]]
    end

    it "answers nothing outside the music" do
      expect([reader.at("0:4"), reader.at("4:1")]).to eq [nil, nil]
    end
  end

  describe "the key regions" do
    let(:flow) do
      flow_for(
        "c e g c'|f e d c|d ^f g b|a g ^f d|g b d ^f|g d ^f g|g d ^f2|g2 d2|e f g e|f d B d|c4|]",
        "C2 E2|F,2 G,2|G,2 B,2|D2 D2|G,2 B,2|G,2 D2|G,2 ^F,2|G,2 B,2|C2 C2|F,2 G,2|C4|]"
      )
    end

    it "reads one key for each bar, beginning and ending in the home key" do
      expect(reader.key_regions.map { |region| [region.bar_number, region.key.name] }).to eq [[1, "C major"], [3, "G major"], [9, "C major"]]
    end

    it "answers the key in force in a bar" do
      expect([1, 2, 3, 8, 9, 11].map { |bar_number| reader.key_at(bar_number).name })
        .to eq ["C major", "C major", "G major", "G major", "C major", "C major"]
    end

    it "answers the key in force at a position" do
      expect([reader.key_at("3:2").name, reader.key_at(flow.position(9, 1, 0)).name]).to eq ["G major", "C major"]
    end

    it "answers the first key before the first bar" do
      expect(reader.key_at(0).name).to eq "C major"
    end

    it "answers no key for a flow in which nothing sounds" do
      silent = described_class.new(HeadMusic::Content::Flow.new)
      expect([silent.key_regions, silent.key_at(1)]).to eq [[], nil]
    end
  end
end
