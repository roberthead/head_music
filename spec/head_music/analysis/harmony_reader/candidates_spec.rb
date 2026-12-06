require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Candidates do
  subject(:candidates) { described_class.for(key) }

  def chord(root, quality)
    HeadMusic::Analysis::ChordVocabulary.chord(HeadMusic::Rudiment::Spelling.get(root).pitch_class.to_i, quality)
  end

  def numerals(rank)
    namer = HeadMusic::Analysis::HarmonyReader::Namer.new(key)
    candidates.by_index.compact.select { |candidate| candidate.rank == rank }.map { |candidate| namer.name(candidate.chord).numeral }
  end

  let(:key) { HeadMusic::Rudiment::Key.get("C major") }

  it "is one for a key, however often it is asked for" do
    expect(described_class.for(HeadMusic::Rudiment::Key.get("C major"))).to equal candidates
  end

  describe "the chords of a major key" do
    it "ranks I, IV, V, and V7 first" do
      expect(numerals(0)).to contain_exactly("I", "IV", "V", "V7")
    end

    it "ranks ii, vi, vii°, ii7, and viiø7 second" do
      expect(numerals(1)).to contain_exactly("ii", "vi", "vii°", "ii7", "viiø7")
    end

    it "ranks iii, iii7, vi7, and vii°7 as rare" do
      expect(numerals(2)).to contain_exactly("iii", "iii7", "vi7", "vii°7")
    end

    it "adds V, V7, vii°, vii°7, and viiø7 of each major degree, and all but viiø7 of each minor one" do
      expect(numerals(3)).to contain_exactly(
        "V/ii", "V7/ii", "vii°/ii", "vii°7/ii", "V/iii", "V7/iii", "vii°/iii", "vii°7/iii",
        "V7/IV", "vii°/IV", "vii°7/IV", "viiø7/IV", "V/V", "V7/V", "vii°/V", "vii°7/V", "viiø7/V",
        "V/vi", "V7/vi", "vii°/vi", "vii°7/vi"
      )
    end

    it "keeps a chord of the key as the key's own, though it could be applied" do
      expect(candidates[chord("C", :major_triad)]).to have_attributes(rank: 0, degree: 1, applied_to: nil, applied?: false)
    end

    it "counts an applied chord's degree in the key of the degree it is applied to" do
      expect(candidates[chord("D", :major_minor_seventh_chord)]).to have_attributes(rank: 3, degree: 5, applied_to: "V", applied?: true)
      expect(candidates[chord("C♯", :diminished_triad)]).to have_attributes(degree: 7, applied_to: "ii")
    end

    it "masks every other chord out" do
      masked = [chord("B♭", :major_triad), chord("C", :minor_triad), chord("F", :major_minor_seventh_chord), chord("C", :minor_minor_seventh_chord)]
      expect(masked.map { |chord| [candidates[chord], candidates.include?(chord)] }).to all eq [nil, false]
      expect(candidates.include?(chord("G", :major_triad))).to be true
    end

    it "allows 34 of the 84" do
      expect(candidates.by_index.length).to eq 84
      expect(candidates.by_index.compact.length).to eq 34
    end
  end

  describe "the chords of a minor key" do
    let(:key) { HeadMusic::Rudiment::Key.get("A minor") }

    it "ranks i, iv, V, and V7 first, V with the raised leading tone" do
      expect(numerals(0)).to contain_exactly("i", "iv", "V", "V7")
      expect(candidates[chord("E", :major_triad)].rank).to eq 0
    end

    it "ranks ii°, III, VI, vii°, iiø7, and vii°7 second" do
      expect(numerals(1)).to contain_exactly("ii°", "III", "VI", "vii°", "iiø7", "vii°7")
    end

    it "ranks VII, v, IV, and the minor sevenths as rare" do
      expect(numerals(2)).to contain_exactly("VII", "v", "IV", "iv7", "i7", "v7")
    end

    it "puts vii° on the leading tone and VII on the subtonic" do
      expect([candidates[chord("G♯", :diminished_triad)], candidates[chord("G", :major_triad)]].map { |candidate| [candidate.degree, candidate.rank] })
        .to eq [[7, 1], [7, 2]]
    end

    it "applies chords to III, iv, V, VI, and VII" do
      expect(candidates.by_index.compact.filter_map(&:applied_to).uniq).to contain_exactly("III", "iv", "V", "VI", "VII")
    end

    it "keeps VII as the key's own, not V of III" do
      expect(candidates[chord("G", :major_triad)].applied_to).to be_nil
      expect(candidates[chord("G", :major_minor_seventh_chord)].applied_to).to eq "III"
    end
  end

  describe "the evidence an applied chord needs" do
    def evidence(root, quality, within = candidates)
      within[chord(root, quality)].evidence
    end

    it "is none for a chord of the key" do
      expect([evidence("C", :major_triad), evidence("B", :diminished_triad)]).to eq [[], []]
    end

    it "is any member outside the scale: the raised third of V of V, the lowered seventh of V7 of IV" do
      expect([evidence("D", :major_triad), evidence("C", :major_minor_seventh_chord)]).to eq [[[6]], [[10]]]
    end

    it "holds the leading tone with it for a leading tone chord, so B flat and D alone are no viiø7 of IV" do
      expect([evidence("C♯", :diminished_triad), evidence("E", :half_diminished_seventh_chord)]).to eq [[[1]], [[4, 10]]]
    end

    it "is the tritone of a chord that lies whole in the scale, as V7 of III does in minor" do
      minor = described_class.for(HeadMusic::Rudiment::Key.get("A minor"))
      expect(evidence("G", :major_minor_seventh_chord, minor)).to eq [[11, 5]]
    end

    it "is the tritone for a chord applied to VII in minor: the raised sixth alone is the melodic minor's" do
      minor = described_class.for(HeadMusic::Rudiment::Key.get("A minor"))
      expect([evidence("F♯", :diminished_triad, minor), evidence("D", :major_minor_seventh_chord, minor)]).to eq [[[6, 0]], [[6, 0]]]
      expect(evidence("F♯", :diminished_seventh_chord, minor)).to eq [[6, 3]]
    end

    it "is heard when one of its sets sounds whole" do
      seventh = candidates[chord("E", :half_diminished_seventh_chord)]
      heard = [[10, 2], [4, 10]].map { |numbers| Array.new(12, 0.0).tap { |weights| numbers.each { |number| weights[number] = 0.5 } } }
      expect(heard.map { |weights| seventh.heard_in?(weights) }).to eq [false, true]
    end
  end

  describe "the spelling of a chord's notes" do
    def spelled_by(root, quality, *names)
      candidates[chord(root, quality)].spelled_by?(names.map { |name| HeadMusic::Rudiment::Spelling.get(name) })
    end

    it "is its numeral's: the diminished seventh of the key on B, and that of vi on G sharp" do
      own, applied = [chord("B", :diminished_seventh_chord), chord("G♯", :diminished_seventh_chord)].map { |chord| candidates[chord] }
      expect([own.numeral.numeral, own.spellings.map(&:to_s), applied.numeral.numeral, applied.spellings.map(&:to_s)])
        .to eq ["vii°7", %w[B D F A♭], "vii°7/vi", %w[G♯ B D F]]
    end

    it "tells two chords of the same pitch classes apart by the note sounding" do
      expect([spelled_by("B", :diminished_seventh_chord, "A♭"), spelled_by("G♯", :diminished_seventh_chord, "A♭")]).to eq [true, false]
      expect([spelled_by("B", :diminished_seventh_chord, "G♯"), spelled_by("G♯", :diminished_seventh_chord, "G♯")]).to eq [false, true]
    end

    it "is not contradicted by a note the chord does not hold, nor by silence" do
      expect([spelled_by("C", :major_triad, "F♯", "D♭"), spelled_by("C", :major_triad)]).to eq [true, true]
    end

    it "masks a chord a sounding note is misspelled for" do
      weights = Array.new(12, 0.0).tap { |beat| [8, 11, 2].each { |number| beat[number] = 1.0 } }
      flat, sharp = %w[A♭ G♯].map { |name| candidates.scores(weights, spellings: [HeadMusic::Rudiment::Spelling.get(name)]) }
      on_g_sharp = HeadMusic::Analysis::ChordVocabulary.chords.index(chord("G♯", :diminished_triad))
      expect([flat[on_g_sharp], sharp[on_g_sharp] > 1]).to eq [described_class::MASKED, true]
    end
  end

  describe "a chord's function" do
    def function(root, quality, within = candidates)
      within[chord(root, quality)].function
    end

    it "is the dominant for V, V7, and the leading tone chords of the key" do
      qualities = {"G" => %i[major_triad major_minor_seventh_chord], "B" => %i[diminished_triad half_diminished_seventh_chord diminished_seventh_chord]}
      expect(qualities.flat_map { |root, list| list.map { |quality| function(root, quality) } }.uniq).to eq [[:dominant, nil]]
    end

    it "is the dominant of the degree an applied chord leans on" do
      expect([function("D", :major_minor_seventh_chord), function("F♯", :diminished_triad)]).to eq [[:dominant, "V"], [:dominant, "V"]]
    end

    it "is none for any other chord, the minor v and the subtonic VII among them" do
      minor = described_class.for(HeadMusic::Rudiment::Key.get("A minor"))
      expect([function("D", :minor_triad), function("E", :minor_triad, minor), function("G", :major_triad, minor), function("B", :diminished_triad, minor)]).to all be_nil
      expect(function("G♯", :diminished_triad, minor)).to eq [:dominant, nil]
    end
  end

  describe "a note foreign to the chord and the key" do
    def weights_of(given)
      Array.new(12, 0.0).tap { |weights| given.each { |number, weight| weights[number] = weight } }
    end

    it "is one of a quarter of a beat's weight that neither holds" do
      subdominant = chord("F", :major_triad)
      expect([0.25, 0.2].map { |weight| candidates.foreign_to?(subdominant, weights_of(5 => 1.0, 1 => weight)) }).to eq [true, false]
    end

    it "is no note of the chord, though the key has none such" do
      expect(candidates.foreign_to?(chord("C", :major_minor_seventh_chord), weights_of(0 => 1.0, 10 => 1.0))).to be false
    end

    it "is neither form of the sixth or seventh degree in minor" do
      minor = described_class.for(HeadMusic::Rudiment::Key.get("A minor"))
      tonic = chord("A", :minor_triad)
      expect([5, 6, 7, 8].map { |number| minor.foreign_to?(tonic, weights_of(number => 1.0)) }).to eq [false, false, false, false]
      expect(minor.foreign_to?(tonic, weights_of(10 => 1.0))).to be true
    end
  end

  describe "what a chord costs before a note is heard" do
    def cost(root, quality)
      candidates[chord(root, quality)].cost.round(4)
    end

    it "is nothing for a primary triad" do
      expect(cost("C", :major_triad)).to eq 0.0
    end

    it "is more for a seventh chord" do
      expect(cost("G", :major_minor_seventh_chord)).to eq 0.05
    end

    it "is more by rank" do
      expect([cost("D", :minor_triad), cost("E", :minor_triad)]).to eq [0.08, 0.2]
    end

    it "is more for each member outside the key's scale" do
      expect([cost("D", :major_triad), cost("C♯", :diminished_seventh_chord)]).to eq [0.28, 0.41]
    end

    it "counts both sixths and both sevenths as the scale's in minor" do
      minor = described_class.for(HeadMusic::Rudiment::Key.get("A minor"))
      costs = [chord("E", :major_triad), chord("G", :major_triad), chord("D", :major_triad)].map { |chord| minor[chord].cost.round(4) }
      expect(costs).to eq [0.0, 0.2, 0.2]
    end
  end

  describe "the scores of a beat" do
    let(:weights) { Array.new(12, 0.0).tap { |weights| [0, 4, 7].each { |number| weights[number] = 1.0 } } }
    let(:scores) { candidates.scores(weights, bass_number: 0, bass_weight: 1.0) }
    let(:vocabulary) { HeadMusic::Analysis::ChordVocabulary.chords }

    it "scores each of the 84 chords, in the vocabulary's order" do
      expect(scores.length).to eq 84
      expect(vocabulary[scores.each_index.max_by { |index| scores[index] }]).to eq chord("C", :major_triad)
    end

    it "scores a masked chord beneath every chord of the key" do
      masked, allowed = scores.each_index.partition { |index| candidates.by_index[index].nil? }
      own = allowed.reject { |index| candidates.by_index[index].applied? }
      expect(masked.map { |index| scores[index] }.uniq).to eq [described_class::MASKED]
      expect(own.map { |index| scores[index] }.min).to be > described_class::MASKED
    end

    it "masks an applied chord whose evidence does not sound: D and A alone are no V of V" do
      dyad = Array.new(12, 0.0).tap { |weights| [2, 9].each { |number| weights[number] = 1.0 } }
      expect(candidates.scores(dyad)[vocabulary.index(chord("D", :major_triad))]).to eq described_class::MASKED
    end

    it "masks an applied chord of which one note sounds: F sharp over A flat is no V of V" do
      lone = Array.new(12, 0.0).tap { |weights| [6, 8].each { |number| weights[number] = 1.0 } }
      expect(candidates.scores(lone)[vocabulary.index(chord("D", :major_triad))]).to eq described_class::MASKED
    end

    it "scores an applied chord whose raised third sounds" do
      raised = Array.new(12, 0.0).tap { |weights| [2, 6].each { |number| weights[number] = 1.0 } }
      expect(candidates.scores(raised)[vocabulary.index(chord("D", :major_triad))]).to be > 1
    end

    it "scores a chord as its fit, with the bass" do
      fit = HeadMusic::Analysis::HarmonyReader::Fit.new(weights, bass_number: 0, bass_weight: 1.0)
      expect(scores[vocabulary.index(chord("C", :major_triad))]).to eq fit.score(candidates[chord("C", :major_triad)])
    end
  end
end
