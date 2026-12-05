require "spec_helper"

describe HeadMusic::Analysis::RomanNumeral do
  def numeral(degree, quality, key = "C major", **options)
    described_class.new(degree: degree, quality: quality, key: key, **options)
  end

  def spelled(roman_numeral)
    roman_numeral.spellings.map(&:to_s)
  end

  describe "#numeral" do
    {
      [1, :major_triad] => %w[I I6 I64],
      [2, :minor_triad] => %w[ii ii6 ii64],
      [7, :diminished_triad] => %w[vii° vii°6 vii°64],
      [5, :major_minor_seventh_chord] => %w[V7 V65 V43 V42],
      [2, :minor_minor_seventh_chord] => %w[ii7 ii65 ii43 ii42],
      [2, :half_diminished_seventh_chord] => %w[iiø7 iiø65 iiø43 iiø42],
      [7, :diminished_seventh_chord] => %w[vii°7 vii°65 vii°43 vii°42]
    }.each do |(degree, quality), expected|
      it "writes the #{quality.to_s.tr("_", " ")} on degree #{degree} as #{expected.join(", ")}" do
        expect(expected.each_index.map { |inversion| numeral(degree, quality, inversion: inversion).numeral }).to eq expected
      end
    end

    it "writes each degree" do
      qualities = %i[major_triad minor_triad minor_triad major_triad major_triad minor_triad diminished_triad]
      expect(qualities.each_with_index.map { |quality, index| numeral(index + 1, quality).numeral })
        .to eq %w[I ii iii IV V vi vii°]
    end

    it "is in root position unless told otherwise" do
      expect(numeral(4, :major_triad).inversion).to eq 0
    end
  end

  describe "#figure" do
    it "is empty for a triad in root position" do
      expect(numeral(1, :major_triad).figure).to eq ""
    end

    it "is the figured bass of the inversion" do
      expect([numeral(1, :major_triad, inversion: 2).figure, numeral(5, :major_minor_seventh_chord, inversion: 3).figure]).to eq %w[64 42]
    end
  end

  describe "#seventh?" do
    it "tells the seventh chords from the triads" do
      sevenths = HeadMusic::Analysis::ChordVocabulary::QUALITIES.select { |quality| numeral(1, quality).seventh? }
      expect(sevenths).to eq %i[major_minor_seventh_chord minor_minor_seventh_chord half_diminished_seventh_chord diminished_seventh_chord]
    end
  end

  describe "#to_s" do
    it "names the chord in its key" do
      expect(numeral(5, :major_minor_seventh_chord, "G major").to_s).to eq "V7 in G major"
    end

    it "names an applied chord in the key it is read in" do
      expect(numeral(5, :major_minor_seventh_chord, applied_to: "V", inversion: 1).to_s).to eq "V65/V in C major"
    end

    it "is what inspect shows" do
      expect(numeral(1, :minor_triad, "F♯ minor").inspect).to eq "#<HeadMusic::Analysis::RomanNumeral i in F♯ minor>"
    end
  end

  describe "the chord's notes" do
    it "spells the root in the key" do
      expect(numeral(5, :major_minor_seventh_chord, "G major").root_spelling).to eq "D"
    end

    it "spells the chord from its root, whatever the inversion" do
      expect(spelled(numeral(5, :major_minor_seventh_chord, "G major", inversion: 2))).to eq %w[D F♯ A C]
    end

    it "answers the pitch classes and their numbers" do
      chord = numeral(2, :minor_triad, "B♭ major")
      expect(chord.pitch_classes).to eq chord.spellings.map(&:pitch_class)
      expect(chord.pitch_class_numbers).to eq [0, 3, 7]
    end

    it "spells a key with many sharps" do
      expect(spelled(numeral(7, :diminished_triad, "C♯ major"))).to eq %w[B♯ D♯ F♯]
    end
  end

  describe "in a minor key" do
    it "tells the subtonic triad from the leading-tone triad by quality" do
      expect([numeral(7, :major_triad, "C minor").numeral, numeral(7, :diminished_triad, "C minor").numeral]).to eq %w[VII vii°]
    end

    it "roots VII on the subtonic" do
      expect(spelled(numeral(7, :major_triad, "C minor"))).to eq %w[B♭ D F]
    end

    it "roots vii° and vii°7 on the raised leading tone" do
      expect([spelled(numeral(7, :diminished_triad, "C minor")), spelled(numeral(7, :diminished_seventh_chord, "C minor"))])
        .to eq [%w[B D F], %w[B D F A♭]]
    end

    it "gives V and V7 the raised leading tone" do
      expect([spelled(numeral(5, :major_triad, "C minor")), spelled(numeral(5, :major_minor_seventh_chord, "A minor"))])
        .to eq [%w[G B D], %w[E G♯ B D]]
    end

    it "spells the chords of the scale as the signature has them" do
      expect([spelled(numeral(1, :minor_triad, "C minor")), spelled(numeral(2, :half_diminished_seventh_chord, "C minor")), spelled(numeral(6, :major_triad, "C minor"))])
        .to eq [%w[C E♭ G], %w[D F A♭ C], %w[A♭ C E♭]]
    end
  end

  describe "an applied chord" do
    let(:five_of_five) { numeral(5, :major_minor_seventh_chord, applied_to: "V") }

    it "is applied" do
      expect([five_of_five.applied?, numeral(5, :major_minor_seventh_chord).applied?]).to eq [true, false]
    end

    it "counts its degree in the key of the degree tonicized" do
      expect([five_of_five.numeral, five_of_five.root_spelling.to_s, spelled(five_of_five)]).to eq ["V7/V", "D", %w[D F♯ A C]]
    end

    it "keeps the key it is read in, beside the key it is counted in" do
      expect([five_of_five.key.name, five_of_five.local_key.name]).to eq ["C major", "G major"]
    end

    it "counts in its own key when it is not applied" do
      expect(numeral(5, :major_triad).local_key.name).to eq "C major"
    end

    it "tonicizes a minor degree written in lower case" do
      chord = numeral(5, :major_minor_seventh_chord, applied_to: "ii", inversion: 1)
      expect([chord.numeral, chord.local_key.name, spelled(chord)]).to eq ["V65/ii", "D minor", %w[A C♯ E G]]
    end

    it "roots vii°7 on the leading tone of the degree tonicized" do
      chord = numeral(7, :diminished_seventh_chord, applied_to: "V")
      expect([chord.numeral, spelled(chord)]).to eq ["vii°7/V", %w[F♯ A C E♭]]
    end

    it "roots vii°7 of a minor degree on its raised leading tone" do
      expect(spelled(numeral(7, :diminished_seventh_chord, applied_to: "ii"))).to eq %w[C♯ E G B♭]
    end

    it "tonicizes the degrees of a minor key" do
      expect([spelled(numeral(5, :major_triad, "C minor", applied_to: "III")), spelled(numeral(5, :major_triad, "C minor", applied_to: "VII")), spelled(numeral(5, :major_minor_seventh_chord, "C minor", applied_to: "iv"))])
        .to eq [%w[B♭ D F], %w[F A C], %w[C E G B♭]]
    end
  end

  describe "as a value" do
    it "equals another of the same degree, quality, inversion, and key" do
      expect(numeral(5, :major_triad, "G major")).to eq numeral(5, "major_triad", HeadMusic::Rudiment::Key.get("G major"))
    end

    it "serves as a hash key" do
      expect({numeral(5, :major_triad) => true}[numeral(5, :major_triad)]).to be true
    end

    it "is one value however its key is named: C is C major" do
      short, long = numeral(5, :major_triad, "C"), numeral(5, :major_triad, "C major")
      expect([short == long, short.eql?(long), short.hash == long.hash, short.key]).to eq [true, true, true, long.key]
    end

    it "differs by inversion, by key, and by what it is applied to" do
      chord = numeral(5, :major_triad)
      others = [numeral(5, :major_triad, inversion: 1), numeral(5, :major_triad, "G major"), numeral(5, :major_triad, applied_to: "V")]
      expect(others).to all(satisfy { |other| other != chord })
    end

    it "is frozen" do
      expect(numeral(1, :major_triad)).to be_frozen
    end
  end

  describe "its arguments" do
    it "refuses a degree outside 1 to 7" do
      [0, 8, 1.5, "V"].each do |degree|
        expect { numeral(degree, :major_triad) }.to raise_error ArgumentError, /degree: must be 1 to 7/
      end
    end

    it "refuses a quality outside the chord vocabulary" do
      expect { numeral(1, :augmented_triad) }.to raise_error ArgumentError, /quality: :augmented_triad is not in the chord vocabulary/
    end

    it "refuses an inversion the quality cannot have" do
      expect { numeral(1, :major_triad, inversion: 3) }.to raise_error ArgumentError, /inversion: 3 is not an inversion of a major triad/
      expect { numeral(5, :major_minor_seventh_chord, inversion: 4) }.to raise_error ArgumentError, /inversion: 4/
      expect { numeral(1, :major_triad, inversion: -1) }.to raise_error ArgumentError, /inversion: -1/
    end

    it "refuses to apply a chord to anything but a bare numeral" do
      ["vii°", "V7", "Ii", "VIII", :V, 5].each do |applied_to|
        expect { numeral(5, :major_triad, applied_to: applied_to) }.to raise_error ArgumentError, /applied_to: must be a degree C major can lean on/
      end
    end

    def keys_leant_on(key, degrees)
      degrees.map { |degree| numeral(5, :major_triad, key, applied_to: degree).local_key.name }
    end

    it "applies a chord to each major or minor triad of a major key but the tonic" do
      expect(keys_leant_on("C major", %w[ii iii IV V vi])).to eq ["D minor", "E minor", "F major", "G major", "A minor"]
    end

    it "applies a chord to each of a minor key, the dominant minor or major" do
      expect(keys_leant_on("A minor", %w[III iv v V VI VII])).to eq ["C major", "D minor", "E minor", "E major", "F major", "G major"]
    end

    it "refuses to apply a chord to the tonic or to a diminished triad: vii° in major, ii° in minor" do
      [["C major", "I"], ["C major", "vii"], ["A minor", "i"], ["A minor", "ii"]].each do |key, applied_to|
        expect { numeral(5, :major_triad, key, applied_to: applied_to) }.to raise_error ArgumentError, /applied_to: must be a degree #{key} can lean on/
      end
    end

    it "refuses a degree in the wrong case, naming the ones allowed" do
      expect { numeral(5, :major_triad, applied_to: "II") }
        .to raise_error ArgumentError, 'applied_to: must be a degree C major can lean on (ii, iii, IV, V, vi), not "II"'
      expect { numeral(5, :major_triad, "A minor", applied_to: "vii") }.to raise_error ArgumentError, /III, iv, v, V, VI, VII/
    end

    it "refuses a key that is neither major nor minor" do
      expect { numeral(1, :major_triad, nil) }.to raise_error ArgumentError, /key: must be a major or minor Key/
      expect { numeral(1, :major_triad, "H major") }.to raise_error ArgumentError, /key: must be a major or minor Key/
    end
  end
end
