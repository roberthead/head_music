require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::ChordPath do
  def index(root, quality)
    HeadMusic::Analysis::ChordVocabulary.chords.index(HeadMusic::Analysis::ChordVocabulary.chord(root, quality))
  end

  # A beat's scores: nothing for any chord but those given.
  def beat(given = {})
    Array.new(84, 0.0).tap { |scores| given.each { |chord, score| scores[chord] = score } }
  end

  def totals(scores, strengths = nil)
    described_class.new(scores, strengths || Array.new(scores.length, 60)).totals
  end

  let(:c) { index(0, :major_triad) }
  let(:c_minor) { index(0, :minor_triad) }
  let(:g) { index(7, :major_triad) }
  let(:g7) { index(7, :major_minor_seventh_chord) }
  let(:f) { index(5, :major_triad) }

  it "totals, for each chord of each beat, the best path through it" do
    result = totals([beat(c => 1.0), beat(c => 1.0), beat(c => 1.0)])
    expect(result.map { |beat_totals| beat_totals[c] }).to eq [3.0, 3.0, 3.0]
  end

  it "reads the beats both ways, so a beat hears what follows as well as what came before" do
    result = totals([beat(g => 0.1), beat(c => 1.0), beat(c => 1.0)])
    expect(result.first[c]).to be > result.first[g]
  end

  it "charges a change of root" do
    result = totals([beat(c => 1.0), beat(g => 1.0)])
    expect([result.first[c], result.last[g]].map { |total| total.round(4) }).to eq [1.7, 1.7]
  end

  it "charges nothing between chords on one root" do
    result = totals([beat(g => 1.0), beat(g7 => 1.0), beat(c => 1.0), beat(c_minor => 1.0)], [100, 60, 100, 60])
    expect(result.first[g]).to eq 4.0 - 0.3 * 0.25
  end

  it "charges a quarter as much to change on a downbeat and three fifths as much on another strong beat" do
    changes = [100, 80, 60].map { |strength| totals([beat(c => 1.0), beat(g => 1.0)], [60, strength]).last[g].round(4) }
    expect(changes).to eq [1.925, 1.82, 1.7]
  end

  it "charges by the beat the change is heard on, whichever way it is read" do
    result = totals([beat(c => 1.0), beat(g => 1.0), beat(g => 1.0)], [60, 100, 60])
    expect(result.map { |beat_totals| beat_totals.max.round(4) }).to eq [2.925, 2.925, 2.925]
  end

  it "holds a chord through a beat that leans a little toward another" do
    result = totals([beat(c => 1.0), beat(c => 0.4, f => 0.6), beat(c => 1.0)])
    expect(result[1][c]).to be > result[1][f]
  end

  it "carries the totals through a silent beat, which has none of its own" do
    result = totals([beat(c => 1.0), nil, nil, beat(g => 1.0)], [100, 60, 80, 60])
    expect(result.map { |beat_totals| beat_totals && beat_totals[c].round(4) }).to eq [1.7, nil, nil, 1.0]
  end

  it "totals nothing where nothing sounds" do
    expect([totals([]), totals([nil, nil])]).to eq [[], [nil, nil]]
  end

  it "leaves its scores as it found them" do
    scores = [beat(c => 1.0).freeze, beat(g => 1.0).freeze].freeze
    expect { totals(scores) }.not_to raise_error
  end
end
