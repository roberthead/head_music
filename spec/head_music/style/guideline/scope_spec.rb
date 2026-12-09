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
        guidelines::LimitParallelImperfectConsonances,
        guidelines::NoParallelPerfectAcrossBarline,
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

  describe "the flow-level guidelines" do
    let(:flow_level) { all_guidelines.select { |guideline| guideline.scope == :flow } }
    let(:chord_readers) do
      [
        guidelines::AvoidCrossRelations,
        guidelines::AvoidOpenFifthChords,
        guidelines::AvoidTripledTones,
        guidelines::ConsonantChords,
        guidelines::FrameWithTonicChords,
        guidelines::KeepUpperVoicesWithinOctave,
        guidelines::LeadingToneCadence,
        guidelines::LimitConsecutiveIncompleteChords,
        guidelines::LimitOuterVoiceSpacing,
        guidelines::LimitSimilarMotionToPerfection,
        guidelines::PreferImperfectOuterIntervals
      ]
    end

    it "hold the length of a flow, a halt of all its voices, its number of voices, and the rules of its chords" do
      expect(flow_level).to contain_exactly(
        guidelines::BarCount, guidelines::KeepOneVoiceMoving, guidelines::VoiceCount, *chord_readers
      )
    end

    it "read the chords wherever the fault lies in the notes marked" do
      expect(flow_level.select { |guideline| guideline < HeadMusic::Style::Guideline::ChordContext }).to match_array(chord_readers)
    end
  end

  # Read from the source, so a new guideline that reads another voice must be
  # given a scope or be named here with the others whose fault has an owner.
  describe "the guidelines that read another voice and stay per voice" do
    let(:company_readers) do
      contexts = [HeadMusic::Style::Guideline::VoiceContext, HeadMusic::Style::Guideline::HarmonicContext]
      contexts.flat_map { |context| context.protected_instance_methods(false) } -
        %i[restruck_on_stronger_beat? subticks_to bar_subticks]
    end
    let(:reader_pattern) { /(?<![\w.:@])(?:#{company_readers.map { |reader| Regexp.escape(reader.to_s) }.join("|")})(?![\w?])/ }
    let(:owned) do
      [
        guidelines::AlwaysMove,
        guidelines::BeginCambiataOnDownbeat,
        guidelines::ConsonantClimax,
        guidelines::ContinueAfterDoubleNeighbor,
        guidelines::EighteenthCenturyDissonanceTreatment,
        guidelines::EmbellishedSuspensionTreatment,
        guidelines::FloridDissonanceTreatment,
        guidelines::FreeDissonanceTreatment,
        guidelines::OnePerBarWithTies,
        guidelines::OneToOneWithTies,
        guidelines::SecondSpeciesBreak,
        guidelines::SetAgainstAnotherVoice,
        guidelines::StartOnPerfectConsonance,
        guidelines::StepOutOfUnison,
        guidelines::SuspensionTreatment,
        guidelines::ThirdSpeciesDissonanceTreatment,
        guidelines::TripleMeterDissonanceTreatment,
        guidelines::WeakBeatDissonanceTreatment
      ]
    end

    def source_of(guideline)
      guideline.ancestors.take_while { |ancestor| ancestor != HeadMusic::Style::Guideline }.select(&:name)
        .map { |ancestor| File.read(Object.const_source_location(ancestor.name).first).gsub(/^\s*#.*$/, "") }.join
    end

    it "are exactly those whose fault belongs to the asking voice" do
      readers = all_guidelines.select { |guideline| guideline.scope == :voice && source_of(guideline).match?(reader_pattern) }

      expect(readers).to match_array(owned)
    end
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
end
