require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Names do
  subject(:names) { described_class.new(HeadMusic::Analysis::HarmonyReader::Evidence.new(beats), keys) }

  def chord(root_number, quality = :major_triad)
    HeadMusic::Analysis::ChordVocabulary.chord(root_number, quality)
  end

  def reading(chord, rival, margin)
    HeadMusic::Analysis::HarmonyReader::Reading.new(chord, rival, margin)
  end

  let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:upper\ne2 e z|^c4|]\nV:lower\nG,2 z2|A,4|]\n") }
  let(:beats) { HeadMusic::Analysis::HarmonyReader::Beats.new(flow) }
  let(:keys) { {1 => HeadMusic::Rudiment::Key.get("C major"), 2 => HeadMusic::Rudiment::Key.get("D minor")} }

  it "makes an ImpliedHarmony at the beat's position, of the notes sounding in it" do
    harmony = names.harmony(beats[0], reading(chord(0), chord(4, :minor_triad), 0.5))
    expect(harmony).to be_a HeadMusic::Analysis::ImpliedHarmony
    expect(harmony).to have_attributes(position: beats[0].position, notes: beats.notes_in(beats[0]), margin: 0.5)
  end

  it "names the chord and its rival in the key of the beat's bar, each on its own bass" do
    harmony = names.harmony(beats[0], reading(chord(0), chord(4, :minor_triad), 0.5))
    expect([harmony.chord.to_s, harmony.rival.to_s, harmony.named?]).to eq ["I64 in C major", "iii6 in C major", true]
    expect(names.harmony(beats[4], reading(chord(9), chord(2, :minor_triad), 0.5)).to_s).to eq "V in D minor"
  end

  it "is ambiguous when the reading is" do
    harmony = names.harmony(beats[0], reading(chord(0), chord(4, :minor_triad), 0.1))
    expect([harmony.ambiguous?, harmony.named?, harmony.to_s]).to eq [true, false, "ambiguous: I64 or iii6 in C major"]
  end

  it "holds the chord's bass while its root holds, but not its rival's" do
    harmonies = beats.first(3).map { |beat| names.harmony(beat, reading(chord(0), chord(4, :minor_triad), 0.5)) }
    expect(harmonies.map { |harmony| [harmony.chord.numeral, harmony.rival.numeral] }).to eq [%w[I64 iii6], %w[I64 iii6], %w[I64 iii]]
  end

  it "is silent, and names nothing, for a beat without a reading" do
    harmony = names.harmony(beats[3], nil)
    expect(harmony).to have_attributes(silent?: true, chord: nil, rival: nil, margin: nil, ambiguous?: false, position: beats[3].position)
  end
end
