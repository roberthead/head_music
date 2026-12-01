require "spec_helper"

describe HeadMusic::Style::Guides::FreeSpeciesHarmony do
  let(:guidelines) { HeadMusic::Style::Guidelines }

  def tier(guide, name)
    guide.items_by_tier[name].map(&:guideline)
  end

  def flow_for(upper, lower)
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/4
      K:Ddor
      V:upper
      #{upper}
      V:lower
      #{lower}
    ABC
  end

  def marked_guidelines(guide, voice)
    guide.assess(voice).guide_item_assessments.reject(&:adherent?).map(&:guideline)
  end

  def item_of(guide, guideline)
    guide.guide_items.detect { |item| item.guideline == guideline }
  end

  describe "tiers" do
    it "teaches free dissonance treatment, the clausula vera, and independent textures" do
      expect(tier(described_class, :primary))
        .to eq [guidelines::FreeDissonanceTreatment, guidelines::ClausulaVera, guidelines::IndependentTextures]
    end

    it "keeps the inherited two-part craft and the preferences about the two figures as background" do
      figure_preferences = [guidelines::BeginCambiataOnDownbeat, guidelines::ContinueAfterDoubleNeighbor]

      expect(tier(described_class, :secondary))
        .to contain_exactly(*described_class::INHERITED_HARMONIC_CRAFT, *figure_preferences)
    end

    it "adds BarCount to the background only when a length is configured" do
      expect(guidelines_of(described_class)).not_to include(guidelines::BarCount)
      expect(tier(described_class.with(bars: 8..12), :secondary)).to include(guidelines::BarCount)
    end

    it "reads an Integer number of bars as an exact count" do
      bar_count = described_class.with(bars: 8).items_by_tier[:secondary].detect { |item| item.guideline == guidelines::BarCount }
      expect(bar_count.config).to eq(bars: 8..8)
    end

    it "leaves the primary tier alone when a length is configured" do
      expect(described_class.with(bars: 8..).items_by_tier[:primary]).to eq described_class.items_by_tier[:primary]
    end
  end

  describe "configured with imitation: and sequence:" do
    let(:both) { described_class.with(imitation: {}, sequence: {}) }

    it "teaches the imitative opening and the sequence beside its own rules" do
      expect(tier(both, :primary))
        .to eq [*tier(described_class, :primary), guidelines::ImitativeOpening, guidelines::SequentialPassage]
    end

    it "adds the limit on a sequence's length to the background, before BarCount" do
      expect(tier(both, :secondary)).to eq [*tier(described_class, :secondary), guidelines::AvoidOverlongSequences]
      expect(tier(both.with(bars: 8), :secondary).last).to eq guidelines::BarCount
    end

    it "has the items it has unconfigured when neither is asked for" do
      expect(described_class.with(imitation: nil, sequence: nil).items_by_tier).to eq described_class.items_by_tier
    end

    it "passes each Hash's settings to its guideline, and the limit to the background" do
      configured = described_class.with(imitation: {offset: 1}, sequence: {statements: 4, limit: 5})
      configs = [guidelines::ImitativeOpening, guidelines::SequentialPassage, guidelines::AvoidOverlongSequences]
        .map { |guideline| item_of(configured, guideline).config }

      expect(configs).to match [include(offset: 1), include(statements: 4), {limit: 5}]
    end

    it "is the same guide whether a Hash's keys are Strings or Symbols" do
      from_strings = described_class.with(imitation: {"offset" => 1}, sequence: {"statements" => 4})

      expect(from_strings).to eq described_class.with(imitation: {offset: 1}, sequence: {statements: 4})
    end

    it "refuses a setting the guideline does not take, one under the other Hash, and a value that is not a Hash" do
      expect { described_class.with(sequence: {length: 3}) }.to raise_error(ArgumentError, /sequence: takes .* not :length/)
      expect { described_class.with(imitation: {direction: :ascending}) }.to raise_error(ArgumentError, /imitation: takes .* not :direction/)
      expect { described_class.with(imitation: [:offset, 1]) }.to raise_error(ArgumentError, /imitation: must be a Hash/)
    end

    it "leaves the limit out for limit: nil, and refuses one below the statements asked for" do
      expect(tier(described_class.with(sequence: {limit: nil}), :secondary)).to eq tier(described_class, :secondary)
      expect { described_class.with(sequence: {statements: 4, limit: 3}) }.to raise_error(ArgumentError, /limit of 3 is below the 4 statements/)
    end

    it "is not changed by a Hash the caller changes after configuring" do
      sequence = {transposition: [2]}
      configured = described_class.with(sequence: sequence)
      sequence[:transposition] << 3

      expect(configured).to eq described_class.with(sequence: {transposition: [2]})
    end
  end

  # The answer at the octave in bars 2 and 3, then a model of four notes
  # stated three times, each a step lower, in bars 4 to 6.
  context "with a passage that opens in imitation and holds a sequence" do
    let(:both) { described_class.with(imitation: {}, sequence: {}) }
    let(:flow) { flow_for("d2 a2|f g a g|a2 f2|a f g a|g e f g|f d e f|e2 ^c2|d4|]", "z4|D2 A2|F G A G|F4|E4|D4|G2 E2|D4|]") }

    it "grades both voices perfectly when asked for both" do
      expect(flow.voices.map { |voice| both.assess(voice).fitness }).to eq [1.0, 1.0]
    end

    it "marks the direction alone when the sequence is asked to rise" do
      rising = described_class.with(imitation: {}, sequence: {direction: :ascending})

      expect(flow.voices.map { |voice| marked_guidelines(rising, voice) }).to eq [[guidelines::SequentialPassage]] * 2
    end
  end

  # A Fux fifth-species exercise is valid free species, its cantus firmus a
  # voice that keeps to whole notes.
  context "with Fux's figure 83" do
    let(:flow) { fux_fifth_species_examples.detect { |example| example.source.end_with?("figure 83") }.flow }

    it "grades both voices perfectly" do
      expect(flow.voices.map { |voice| described_class.assess(voice).fitness }).to eq [1.0, 1.0]
    end
  end

  describe "written faults" do
    context "with an unprepared downbeat dissonance" do
      let(:flow) { flow_for("a4|g4|f2 e2|^c4|d4|]", "D4|A,4|D2 C2|E4|D4|]") }

      it "marks the dissonance, as both dissonance rules see it" do
        expect(marked_guidelines(described_class, flow.voices.first))
          .to contain_exactly(guidelines::FreeDissonanceTreatment, guidelines::ConsonantDownbeats)
      end
    end

    context "with parallel fifths from beat to beat" do
      let(:flow) { flow_for("a4|f g a2|f2 e2|^c4|d4|]", "D4|D C D2|D2 C2|E4|D4|]") }

      it "marks the parallels" do
        expect(marked_guidelines(described_class, flow.voices.first)).to eq [guidelines::NoParallelPerfectWithSyncopation]
      end
    end

    context "with both voices in quarters for three bars" do
      let(:flow) { flow_for("a g f e|f g a b|a g f e|^c4|d4|]", "D E F G|A, B, C D|C B, A, G,|E4|D4|]") }

      it "marks the shared texture" do
        expect(marked_guidelines(described_class, flow.voices.first)).to eq [guidelines::IndependentTextures]
      end
    end

    context "with a cadence in which both voices step the same way" do
      let(:flow) { flow_for("a4|f4|e4|d4|]", "F4|A,4|E4|D4|]") }

      it "marks the cadence" do
        expect(marked_guidelines(described_class, flow.voices.first)).to include(guidelines::ClausulaVera)
      end
    end
  end

  context "with a staggered entry under the whole guide" do
    let(:flow) { flow_for("z2 a2|f2 g a|b2 a2|g f e2|f2 e2|^c4|d4|]", "D4|D2 E2|D2 F2|G2 A2|D4|E4|D4|]") }

    it "marks nothing for the voice entering late" do
      marks = HeadMusic::Style::Guide.get!("free_species").assess(flow.voices.first).guide_item_assessments.flat_map(&:marks)

      expect(marks.map(&:start_position)).to all(be >= HeadMusic::Content::Position.new(flow, "2:1"))
    end
  end

  # How a limit is written must not change what anything else weighs.
  context "with a length limit and a dissonance fault" do
    let(:flow) { flow_for("a4|g4|f2 e2|f2 g2|a2 g2|f2 e2|^c4|d4|]", "D4|A,4|D4|D4|C4|D4|E4|D4|]") }

    it "grades the same under any limit the passage meets" do
      grades = [8.., 8..12, 8].map { |bars| described_class.with(bars: bars).assess(flow.voices.first).fitness }
      expect(grades.uniq.length).to eq 1
      expect(grades.first).to be < 1
    end
  end

  describe "registered as free_species_with_imitation_harmony" do
    let(:with_imitation) { HeadMusic::Style::Guide.get!("free_species_with_imitation_harmony") }
    let(:upper_line) { "d2 a2|f g a g|a2 f2|c2 d2|^c4|d4|]" }
    let(:imitative) { flow_for(upper_line, "z4|D2 A2|F G A G|A2 F2|E4|D4|]") }
    let(:rewritten) { flow_for(upper_line, "z4|D2 F2|D E F G|A2 F2|E4|D4|]") }

    describe "the configuration" do
      it "is free species harmony asked for an imitative opening with the guideline's defaults" do
        expect(with_imitation).to eq described_class.with(imitation: {})
      end

      it "gives its key to any guide configured the same way" do
        expect(described_class.with(imitation: {}).key).to eq "free_species_with_imitation_harmony"
      end

      it "teaches the imitative opening beside what free species harmony teaches" do
        expect(tier(with_imitation, :primary)).to eq [*tier(described_class, :primary), guidelines::ImitativeOpening]
      end

      it "keeps the gates and the background of free species harmony" do
        expect(with_imitation.items_by_tier.slice(:gate, :secondary)).to eq described_class.items_by_tier.slice(:gate, :secondary)
      end

      it "adds BarCount to the background only when a length is configured" do
        expect(guidelines_of(with_imitation)).not_to include(guidelines::BarCount)
        expect(tier(with_imitation.with(bars: 8..12), :secondary)).to include(guidelines::BarCount)
      end

      it "asks by default for any delay and kind at the unison, octave, fifth, or fourth, unchanged" do
        expect(item_of(with_imitation, guidelines::ImitativeOpening).config)
          .to eq(offset: nil, kind: nil, transposition: [1, 4, 5, 8], changes: [])
      end

      it "passes the settings of a new imitation: Hash to the guideline" do
        configured = with_imitation.with(imitation: {offset: "whole", kind: :free, transposition: nil, changes: [:inversion]})

        expect(item_of(configured, guidelines::ImitativeOpening).config)
          .to eq(offset: HeadMusic::Rudiment::RhythmicDuration.get("whole"), kind: :free, transposition: nil, changes: [:inversion])
      end

      it "refuses a setting the guideline cannot read" do
        expect { with_imitation.with(imitation: {transposition: :third}) }.to raise_error(ArgumentError, /transposition:/)
      end

      it "no longer takes a setting as a keyword of its own" do
        expect { with_imitation.with(offset: 1) }.to raise_error(ArgumentError, /offset/)
      end

      it "says that the lines open in imitation, as free species harmony does not" do
        expect([with_imitation.instruction, described_class.instruction].map { |text| text.include?("opening in imitation") })
          .to eq [true, false]
      end

      it "keeps its name and instruction when configured further" do
        further = with_imitation.with(bars: 8..12)

        expect([further.key, further.display_name, further.instruction])
          .to eq [nil, "Free Species With Imitation Harmony", with_imitation.instruction]
      end

      it "takes the registered name from its settings, however it was built" do
        expect(described_class.with(imitation: {kind: :real}).display_name).to eq "Free Species With Imitation Harmony"
      end

      it "gives up the name when it no longer asks for imitation" do
        further = with_imitation.with(imitation: nil)

        expect([further.display_name, further.instruction]).to eq [described_class.display_name, described_class.instruction]
      end

      it "is named for neither registered configuration when it asks for a sequence too, as equal guides have one name" do
        with_sequence = HeadMusic::Style::Guide.get!("free_species_with_sequence_harmony")
        guides = [with_imitation.with(sequence: {}), with_sequence.with(imitation: {}), described_class.with(imitation: {}, sequence: {})]

        expect(guides.map(&:display_name).uniq).to eq [described_class.display_name]
      end
    end

    context "with a passage that opens in imitation" do
      it "grades both voices perfectly" do
        expect(imitative.voices.map { |voice| with_imitation.assess(voice).fitness }).to eq [1.0, 1.0]
      end

      it "grades the opening against the delay asked for" do
        grades = [1, 2].map { |bars| with_imitation.with(imitation: {offset: bars}).assess(imitative.voices.first).fitness }
        expect(grades.first).to eq 1.0
        expect(grades.last).to be < 1
      end

      it "grades a real imitation lower when a tonal answer is asked for" do
        expect(with_imitation.with(imitation: {kind: :tonal}).assess(imitative.voices.first).fitness).to be < 1
      end

      it "grades the octave lower when the fifth is asked for" do
        asked_for_the_fifth = with_imitation.with(imitation: {transposition: :perfect_fifth})

        expect(asked_for_the_fifth.assess(imitative.voices.first).fitness).to be < 1
      end
    end

    context "with the same passage and the answer rewritten" do
      it "marks the opening in both voices, and nothing else" do
        expect(rewritten.voices.map { |voice| marked_guidelines(with_imitation, voice) }).to eq [[guidelines::ImitativeOpening]] * 2
      end

      it "grades both voices lower than the imitative passage" do
        expect(rewritten.voices.map { |voice| with_imitation.assess(voice).fitness }).to all(be_between(0.5, 0.99))
      end

      it "is perfect free species harmony all the same" do
        expect(rewritten.voices.map { |voice| described_class.assess(voice).fitness }).to eq [1.0, 1.0]
      end
    end

    # A cantus firmus exercise opens together and imitates nothing, so the
    # opening is the one thing the guide finds missing.
    context "with Fux's figure 83" do
      let(:flow) { fux_fifth_species_examples.detect { |example| example.source.end_with?("figure 83") }.flow }

      it "marks only the opening" do
        expect(flow.voices.map { |voice| marked_guidelines(with_imitation, voice) }).to eq [[guidelines::ImitativeOpening]] * 2
      end
    end

    describe "the composite" do
      let(:composite) { HeadMusic::Style::Guide.get!("free_species_with_imitation") }
      let(:free_species) { HeadMusic::Style::Guide.get!("free_species") }

      it "is free species configured with an empty imitation: Hash, which answers its key" do
        configured = free_species.with(imitation: {})

        expect([configured == composite, configured.key]).to eq [true, "free_species_with_imitation"]
      end

      it "grades the imitative passage as free species does" do
        voice = imitative.voices.last
        expect(composite.assess(voice).fitness).to eq free_species.assess(voice).fitness
      end

      it "grades the rewritten passage lower than free species does" do
        voice = rewritten.voices.last
        expect(composite.assess(voice).fitness).to be < free_species.assess(voice).fitness
      end
    end
  end

  describe "registered as free_species_with_sequence_harmony" do
    let(:with_sequence) { HeadMusic::Style::Guide.get!("free_species_with_sequence_harmony") }
    let(:lower_line) { "F4|E4|D4|G2 E2|D4|]" }
    let(:sequential) { flow_for("a f g a|g e f g|f d e f|e2 ^c2|d4|]", lower_line) }
    let(:rewritten) { flow_for("a f g a|g2 c'2|b a g f|e2 ^c2|d4|]", lower_line) }
    let(:overlong) { flow_for("d' b c' d'|c' a b c'|b g a b|a f g a|g e f g|f2 d2|e2 ^c2|d4|]", "B4|A4|G4|F4|E4|D4|G2 E2|D4|]") }

    describe "the configuration" do
      it "is free species harmony asked for a sequence with the guideline's defaults" do
        expect(with_sequence).to eq described_class.with(sequence: {})
      end

      it "gives its key to any guide configured the same way" do
        expect(described_class.with(sequence: {}).key).to eq "free_species_with_sequence_harmony"
      end

      it "teaches the sequence beside what free species harmony teaches" do
        expect(tier(with_sequence, :primary)).to eq [*tier(described_class, :primary), guidelines::SequentialPassage]
      end

      it "adds the limit on a sequence's length to the background of free species harmony" do
        expect(tier(with_sequence, :secondary)).to eq [*tier(described_class, :secondary), guidelines::AvoidOverlongSequences]
      end

      it "lets a sequence run as long as the guide asks, and never shorter than three statements" do
        limits = [2, 3, 5].map do |statements|
          item_of(with_sequence.with(sequence: {statements: statements}), guidelines::AvoidOverlongSequences).config
        end
        expect(limits).to eq [{limit: 3}, {limit: 3}, {limit: 5}]
      end

      it "keeps the gates of free species harmony" do
        expect(with_sequence.items_by_tier[:gate]).to eq described_class.items_by_tier[:gate]
      end

      it "adds BarCount to the background only when a length is configured" do
        expect(guidelines_of(with_sequence)).not_to include(guidelines::BarCount)
        expect(tier(with_sequence.with(bars: 8..12), :secondary)).to include(guidelines::BarCount)
      end

      it "asks by default for three statements moving any way" do
        expect(item_of(with_sequence, guidelines::SequentialPassage).config)
          .to eq(statements: 3, offset: nil, kind: nil, transposition: nil, direction: nil)
      end

      it "passes the settings of a new sequence: Hash to the guideline" do
        settings = {statements: 4, offset: "whole", kind: :free, transposition: [2, 3], direction: :descending}
        configured = with_sequence.with(sequence: settings)

        expect(item_of(configured, guidelines::SequentialPassage).config).to eq(
          statements: 4, offset: HeadMusic::Rudiment::RhythmicDuration.get("whole"), kind: :free, transposition: [2, 3], direction: :descending
        )
      end

      it "refuses a setting the guideline cannot read" do
        expect { with_sequence.with(sequence: {direction: :sideways}) }.to raise_error(ArgumentError, /direction:/)
      end

      it "no longer takes a setting as a keyword of its own" do
        expect { with_sequence.with(statements: 4) }.to raise_error(ArgumentError, /statements/)
      end

      it "says that a sequence is worked in, as free species harmony does not" do
        expect([with_sequence.instruction, described_class.instruction].map { |text| text.include?("working a sequence into one of them") })
          .to eq [true, false]
      end

      it "keeps its name and instruction when configured further" do
        further = with_sequence.with(bars: 8..12)

        expect([further.key, further.display_name, further.instruction])
          .to eq [nil, "Free Species With Sequence Harmony", with_sequence.instruction]
      end

      it "is found under its key when its settings are given at their defaults" do
        expect(described_class.with(sequence: {statements: 3, limit: 3}).key).to eq "free_species_with_sequence_harmony"
      end
    end

    context "with a passage that holds a sequence" do
      it "grades both voices perfectly" do
        expect(sequential.voices.map { |voice| with_sequence.assess(voice).fitness }).to eq [1.0, 1.0]
      end

      it "grades the sequence against the direction asked for" do
        grades = %i[descending ascending].map do |direction|
          with_sequence.with(sequence: {direction: direction}).assess(sequential.voices.first).fitness
        end
        expect(grades.first).to eq 1.0
        expect(grades.last).to be < 1
      end

      it "grades three statements lower when four are asked for" do
        expect(with_sequence.with(sequence: {statements: 4}).assess(sequential.voices.first).fitness).to be < 1
      end
    end

    context "with the same passage and the restatements rewritten" do
      it "marks the missing sequence in both voices, and nothing else" do
        expect(rewritten.voices.map { |voice| marked_guidelines(with_sequence, voice) }).to eq [[guidelines::SequentialPassage]] * 2
      end

      it "grades both voices lower than the sequential passage" do
        expect(rewritten.voices.map { |voice| with_sequence.assess(voice).fitness }).to all(be_between(0.5, 0.99))
      end

      it "is perfect free species harmony all the same" do
        expect(rewritten.voices.map { |voice| described_class.assess(voice).fitness }).to eq [1.0, 1.0]
      end
    end

    context "with a sequence of five statements" do
      it "marks the voice that carries it as overlong, and not the other" do
        marked = overlong.voices.map { |voice| marked_guidelines(with_sequence, voice).include?(guidelines::AvoidOverlongSequences) }
        expect(marked).to eq [true, false]
      end

      it "meets the sequence asked for all the same" do
        expect(overlong.voices.flat_map { |voice| marked_guidelines(with_sequence, voice) }).not_to include(guidelines::SequentialPassage)
      end
    end

    describe "the composite" do
      let(:composite) { HeadMusic::Style::Guide.get!("free_species_with_sequence") }
      let(:free_species) { HeadMusic::Style::Guide.get!("free_species") }

      it "is free species configured with an empty sequence: Hash, which answers its key" do
        configured = free_species.with(sequence: {})

        expect([configured == composite, configured.key]).to eq [true, "free_species_with_sequence"]
      end

      it "grades the sequential passage as free species does" do
        voice = sequential.voices.last
        expect(composite.assess(voice).fitness).to eq free_species.assess(voice).fitness
      end

      it "grades the rewritten passage lower than free species does" do
        voice = rewritten.voices.last
        expect(composite.assess(voice).fitness).to be < free_species.assess(voice).fitness
      end
    end
  end
end
