require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Namer do
  subject(:namer) { described_class.new(key) }

  def chord(root, quality)
    HeadMusic::Analysis::ChordVocabulary.chord(number(root), quality)
  end

  def number(spelling)
    HeadMusic::Rudiment::Spelling.get(spelling).pitch_class.to_i
  end

  def numeral(root, quality, bass = nil)
    namer.name(chord(root, quality), bass_number: bass && number(bass)).numeral
  end

  let(:key) { HeadMusic::Rudiment::Key.get("C major") }

  it "answers a RomanNumeral in its key" do
    name = namer.name(chord("G", :major_triad))
    expect(name).to be_a HeadMusic::Analysis::RomanNumeral
    expect(name).to have_attributes(degree: 5, quality: :major_triad, inversion: 0, applied_to: nil, key: key)
  end

  it "gives a chord of the key its degree" do
    names = [["C", :major_triad], ["D", :minor_triad], ["E", :minor_triad], ["F", :major_triad], ["A", :minor_triad], ["B", :diminished_triad]]
    expect(names.map { |root, quality| numeral(root, quality) }).to eq %w[I ii iii IV vi vii°]
  end

  it "names the seventh chords of the key" do
    names = [["G", :major_minor_seventh_chord], ["D", :minor_minor_seventh_chord], ["B", :half_diminished_seventh_chord], ["B", :diminished_seventh_chord]]
    expect(names.map { |root, quality| numeral(root, quality) }).to eq %w[V7 ii7 viiø7 vii°7]
  end

  describe "an applied chord" do
    it "is named by the degree it is the dominant of" do
      expect([numeral("D", :major_minor_seventh_chord), numeral("A", :major_minor_seventh_chord), numeral("E", :major_triad)]).to eq %w[V7/V V7/ii V/vi]
    end

    it "is named by the degree it is the leading tone chord of" do
      expect([numeral("F♯", :diminished_triad), numeral("C♯", :diminished_seventh_chord), numeral("E", :half_diminished_seventh_chord)]).to eq %w[vii°/V vii°7/ii viiø7/IV]
    end

    it "spells its notes in the key of that degree" do
      expect(namer.name(chord("A", :major_minor_seventh_chord)).spellings.map(&:to_s)).to eq %w[A C♯ E G]
    end

    it "takes its inversion as any other chord does" do
      expect(numeral("D", :major_minor_seventh_chord, "F♯")).to eq "V65/V"
    end
  end

  describe "the inversion" do
    it "is the chord member in the bass" do
      expect(%w[C E G].map { |bass| numeral("C", :major_triad, bass) }).to eq %w[I I6 I64]
    end

    it "is a seventh chord's, with the seventh in the bass" do
      expect(%w[G B D F].map { |bass| numeral("G", :major_minor_seventh_chord, bass) }).to eq %w[V7 V65 V43 V42]
    end

    it "is root position without a bass" do
      expect(numeral("C", :major_triad)).to eq "I"
    end

    it "is root position over a bass the chord does not hold" do
      expect(numeral("C", :major_triad, "D")).to eq "I"
    end
  end

  describe "in a minor key" do
    let(:key) { HeadMusic::Rudiment::Key.get("A minor") }

    it "names V and V7 major, with the raised leading tone" do
      expect([numeral("E", :major_triad), numeral("E", :major_minor_seventh_chord)]).to eq %w[V V7]
      expect(namer.name(chord("E", :major_triad)).spellings.map(&:to_s)).to eq %w[E G♯ B]
    end

    it "names vii° and vii°7 on the raised leading tone" do
      names = [namer.name(chord("G♯", :diminished_triad)), namer.name(chord("G♯", :diminished_seventh_chord))]
      expect(names.map(&:numeral)).to eq %w[vii° vii°7]
      expect(names.map { |name| name.root_spelling.to_s }).to eq %w[G♯ G♯]
    end

    it "names VII on the subtonic" do
      name = namer.name(chord("G", :major_triad))
      expect([name.numeral, name.root_spelling.to_s]).to eq %w[VII G]
    end

    it "names the rest by the natural minor scale" do
      names = [["A", :minor_triad], ["B", :diminished_triad], ["C", :major_triad], ["D", :minor_triad], ["F", :major_triad], ["E", :minor_triad]]
      expect(names.map { |root, quality| numeral(root, quality) }).to eq %w[i ii° III iv VI v]
    end

    it "names an applied chord by a degree of the minor key" do
      expect([numeral("G", :major_minor_seventh_chord), numeral("A", :major_minor_seventh_chord), numeral("C♯", :diminished_seventh_chord)]).to eq %w[V7/III V7/iv vii°7/iv]
    end
  end

  it "has no name for a chord the key does not allow" do
    expect(namer.name(chord("B♭", :major_triad))).to be_nil
  end
end
