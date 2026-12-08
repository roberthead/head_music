require "spec_helper"

describe HeadMusic::Style::Guideline::Scope do
  let(:guidelines) { HeadMusic::Style::Guidelines }

  def declare(&body)
    stub_const("SomeGuideline", Class.new(HeadMusic::Style::Guideline)).tap { |klass| klass.class_eval(&body) }
  end

  def all_guidelines
    guidelines.constants.map { |name| guidelines.const_get(name) }
      .select { |constant| constant.is_a?(Class) && constant < HeadMusic::Style::Guideline }
  end

  describe "the declaration" do
    it "defaults to voice" do
      expect(declare {}.scope).to eq :voice
    end

    it "reads back a texture declaration" do
      expect(declare { scope :texture }.scope).to eq :texture
    end

    it "answers texture? from the scope" do
      expect(declare { scope :texture }).to be_texture
      expect(declare {}).not_to be_texture
    end

    it "rejects an unrecognized value, naming the guideline and what it allows" do
      expect { declare { scope :chord } }
        .to raise_error(ArgumentError, /SomeGuideline scope must be one of: voice, texture, flow \(got :chord\)/)
    end
  end

  describe "inheritance" do
    it "passes a declaration down to a subclass" do
      expect(Class.new(declare { scope :texture }).scope).to eq :texture
    end

    it "lets a subclass declare its own" do
      expect(Class.new(declare { scope :texture }) { scope :voice }.scope).to eq :voice
    end

    it "leaves the shared parallel-perfect base per voice, so its subclasses each decide" do
      expect(guidelines::NoParallelPerfect.scope).to eq :voice
    end
  end

  # Each was measured to give the same marks whichever voice of a pair asks.
  # A guideline joins this list only with the same evidence, held by
  # guide_texture_symmetry_spec.rb.
  describe "the texture-level guidelines" do
    let(:measured) do
      [
        guidelines::ApproachPerfectionContrarily,
        guidelines::AuthenticCadence,
        guidelines::AvoidCrossingVoices,
        guidelines::AvoidDirectPerfectConsonances,
        guidelines::AvoidDoubledLeadingTone,
        guidelines::AvoidOverlappingVoices,
        guidelines::AvoidParallelPerfectWithinBar,
        guidelines::ClausulaVera,
        guidelines::ConsonantDownbeats,
        guidelines::ImitativeOpening,
        guidelines::IndependentTextures,
        guidelines::KeepOneVoiceMoving,
        guidelines::NoParallelPerfectOnDownbeats,
        guidelines::NoParallelPerfectWithSyncopation,
        guidelines::NoStrongBeatUnisons,
        guidelines::NoUnisonsInMiddle,
        guidelines::OneToOne,
        guidelines::PreferContraryMotion,
        guidelines::PreferImperfect,
        guidelines::SequentialPassage
      ]
    end

    it "are exactly the measured guidelines" do
      expect(all_guidelines.select(&:texture?)).to match_array(measured)
    end
  end

  it "holds the length of a flow to the flow" do
    expect(all_guidelines.select { |guideline| guideline.scope == :flow }).to eq [guidelines::BarCount]
  end

  describe "a flow guideline" do
    let(:flow) do
      HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\nV:1\nc | d |]\nV:2\ne | f |]\nV:3\nC | G |]\n")
    end
    let(:guideline) { declare { scope :flow } }

    it "is analysed once for a voice, whatever the other voices" do
      expect(guideline.companions_of(flow.voices.first)).to eq [nil]
    end

    it "is analysed once for a flow, whatever the written voices" do
      expect(guideline.analysis_pairs(flow, flow.voices)).to eq [[flow.voices.first, nil]]
    end
  end

  it "keeps the guideline that depends on which voice asks per voice" do
    expect(guidelines::NoParallelPerfectAcrossBarline.scope).to eq :voice
  end
end
