require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Basses do
  subject(:basses) { described_class.new(HeadMusic::Analysis::HarmonyReader::Evidence.new(beats)) }

  def flow_for(upper, lower)
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/8\nK:C\nV:upper\n#{upper}\nV:lower\n#{lower}\n")
  end

  def chord(root_number, quality = :major_triad)
    HeadMusic::Analysis::ChordVocabulary.chord(root_number, quality)
  end

  let(:beats) { HeadMusic::Analysis::HarmonyReader::Beats.new(flow) }
  let(:tonic) { chord(0) }
  let(:dominant) { chord(7) }

  describe "the bass under a chord" do
    let(:flow) { flow_for("c2 c2 c2 c2|]", "E2 DE FG z2|]") }

    it "is the lower voice's note on the beat when the chord holds it" do
      expect(basses.under(beats[0], tonic)).to eq 4
    end

    it "is the lower voice's first note of the chord in the beat otherwise" do
      expect([basses.under(beats[1], tonic), basses.under(beats[2], tonic)]).to eq [4, 7]
    end
  end

  describe "when the lower voice sounds no note of the chord" do
    let(:flow) { flow_for("e2 g2 e2 d2|d2 d2 c4|]", "E2 z2 D2 z2|G,2 z2 z4|]") }

    it "is the bass the chord last stood on, while its root holds" do
      expect(beats.first(3).map { |beat| basses.under(beat, tonic) }).to eq [4, 4, 4]
    end

    it "is held from one chord on the root to another" do
      basses.under(beats[4], dominant)
      expect(basses.under(beats[5], chord(7, :major_minor_seventh_chord))).to eq 7
    end

    it "is not held once the root has changed" do
      basses.under(beats[0], tonic)
      basses.under(beats[4], dominant)
      expect(basses.under(beats[6], tonic)).to be_nil
    end

    it "is not held past a rest, the root unchanged" do
      basses.under(beats[0], tonic)
      basses.rest
      expect(basses.under(beats[1], tonic)).to be_nil
    end

    it "is not held by a chord without that note" do
      basses.under(beats[0], tonic)
      expect(basses.under(beats[1], chord(0, :minor_triad))).to be_nil
    end

    it "is nothing where no bass has sounded, the upper voice being none" do
      expect(basses.under(beats[1], tonic)).to be_nil
    end
  end

  describe "the bass sounding under a chord" do
    let(:flow) { flow_for("e2 g2|]", "E2 z2|]") }

    it "is the lower voice's in the beat, and never held" do
      basses.under(beats[0], tonic)
      expect([basses.sounding(beats[0], tonic), basses.sounding(beats[1], tonic)]).to eq [4, nil]
    end

    it "leaves the bass held as it was" do
      basses.under(beats[0], tonic)
      basses.sounding(beats[0], chord(4, :minor_triad))
      expect(basses.under(beats[1], tonic)).to eq 4
    end
  end
end
