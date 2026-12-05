require "spec_helper"

describe HeadMusic::Analysis::ImpliedHarmony do
  def numeral(degree, quality)
    HeadMusic::Analysis::RomanNumeral.new(degree: degree, quality: quality, key: "G major")
  end

  let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/8\nK:G\nV:upper\nc B A c|]\nV:lower\nD,4|]\n") }
  let(:notes) { flow.voices.flat_map(&:notes) }
  let(:position) { flow.position("1:1") }
  let(:dominant_seventh) { numeral(5, :major_minor_seventh_chord) }
  let(:leading_tone_triad) { numeral(7, :diminished_triad) }

  def pitches(found)
    found.map { |note| note.pitch.to_s }
  end

  context "when the beat is named" do
    subject(:harmony) { described_class.new(position: position, notes: notes, chord: dominant_seventh, rival: leading_tone_triad, margin: 0.6) }

    it "holds what it was given" do
      expect([harmony.position, harmony.chord, harmony.rival, harmony.margin, harmony.notes]).to eq [position, dominant_seventh, leading_tone_triad, 0.6, notes]
    end

    it "is named, and neither ambiguous nor silent" do
      expect([harmony.named?, harmony.ambiguous?, harmony.silent?]).to eq [true, false, false]
    end

    it "picks out the notes that belong to the chord" do
      expect(pitches(harmony.chord_tones)).to eq %w[C5 A4 C5 D3]
    end

    it "answers for one note" do
      expect(notes.map { |note| harmony.chord_tone?(note) }).to eq [true, false, true, true, true]
    end

    it "counts no note from elsewhere as its chord tone, though it be the same pitch at the same position" do
      other = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/8\nK:G\nc4|]\n").voices.first.notes.first
      expect(harmony.chord_tone?(other)).to be false
    end

    it "reads as its chord" do
      expect(harmony.to_s).to eq "V7 in G major"
    end

    it "shows its position and its chord when inspected" do
      expect(harmony.inspect).to eq "#<HeadMusic::Analysis::ImpliedHarmony 1:1:000 V7 in G major>"
    end
  end

  context "when the beat is ambiguous" do
    subject(:harmony) { described_class.new(position: position, notes: notes, chord: dominant_seventh, rival: leading_tone_triad, margin: 0.05, ambiguous: true) }

    it "is ambiguous and not named" do
      expect([harmony.named?, harmony.ambiguous?, harmony.silent?]).to eq [false, true, false]
    end

    it "still holds the leading chord and its rival" do
      expect([harmony.chord, harmony.rival]).to eq [dominant_seventh, leading_tone_triad]
    end

    it "still picks out the leading chord's tones" do
      expect(pitches(harmony.chord_tones)).to eq %w[C5 A4 C5 D3]
    end

    it "reads as both chords" do
      expect(harmony.to_s).to eq "ambiguous: V7 or vii° in G major"
    end
  end

  context "when nothing sounds in the beat" do
    subject(:harmony) { described_class.new(position: position) }

    it "is silent, and neither named nor ambiguous" do
      expect([harmony.silent?, harmony.named?, harmony.ambiguous?]).to eq [true, false, false]
    end

    it "has no chord, rival, margin, or chord tones" do
      expect([harmony.chord, harmony.rival, harmony.margin, harmony.notes, harmony.chord_tones]).to eq [nil, nil, nil, [], []]
    end

    it "reads as silent" do
      expect(harmony.to_s).to eq "silent"
    end
  end

  context "when notes sound and no chord is read" do
    subject(:harmony) { described_class.new(position: position, notes: notes) }

    it "is neither named nor silent" do
      expect([harmony.named?, harmony.silent?]).to eq [false, false]
    end

    it "has no chord tones" do
      expect([harmony.chord_tones, harmony.chord_tone?(notes.first)]).to eq [[], false]
    end

    it "reads as unnamed" do
      expect(harmony.to_s).to eq "unnamed"
    end
  end

  describe "as a value" do
    it "equals another with the same answer" do
      expect(described_class.new(position: position, notes: notes, chord: dominant_seventh))
        .to eq described_class.new(position: flow.position("1:1"), notes: notes.dup, chord: numeral(5, :major_minor_seventh_chord))
    end

    it "is frozen, with its notes, and leaves the list it was given alone" do
      harmony = described_class.new(position: position, notes: notes)
      expect([harmony.frozen?, harmony.notes.frozen?, notes.frozen?]).to eq [true, true, false]
    end
  end
end
