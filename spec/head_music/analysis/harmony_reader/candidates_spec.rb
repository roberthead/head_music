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

    it "counts both sevenths as the scale's in minor" do
      minor = described_class.for(HeadMusic::Rudiment::Key.get("A minor"))
      expect([minor[chord("E", :major_triad)].cost, minor[chord("G", :major_triad)].cost.round(4)]).to eq [0.0, 0.2]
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
      expect(masked.map { |index| scores[index] }.uniq).to eq [described_class::MASKED]
      expect(allowed.map { |index| scores[index] }.min).to be > described_class::MASKED
    end

    it "scores a chord as its fit, with the bass" do
      fit = HeadMusic::Analysis::HarmonyReader::Fit.new(weights, bass_number: 0, bass_weight: 1.0)
      expect(scores[vocabulary.index(chord("C", :major_triad))]).to eq fit.score(candidates[chord("C", :major_triad)])
    end
  end
end
