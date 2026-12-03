require "spec_helper"

describe HeadMusic::Style::Guides::EighteenthCenturyHarmony do
  let(:guidelines) { HeadMusic::Style::Guidelines }
  let(:lower) { "C4|C F G G,|C4|]" }
  let(:resolved) { flow_for("e g f e|e d c B|c4|]", lower) }
  let(:unresolved) { flow_for("e g f a|e d c B|c4|]", lower) }

  def tier(guide, name)
    guide.items_by_tier[name].map(&:guideline)
  end

  def flow_for(upper, lower)
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/4
      K:C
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

  it "is a harmony guide" do
    expect(described_class.category).to eq :harmony
  end

  describe "tiers" do
    it "teaches the style's dissonance treatment and the authentic cadence" do
      expect(tier(described_class, :primary))
        .to eq [guidelines::EighteenthCenturyDissonanceTreatment, guidelines::AuthenticCadence]
    end

    it "keeps two preferences about the strong beats and Kennan's two-voice craft as background" do
      expect(tier(described_class, :secondary)).to eq [
        guidelines::NoParallelPerfectOnDownbeats, guidelines::PreferImperfect,
        guidelines::AvoidDirectPerfectConsonances, guidelines::AvoidParallelPerfectWithinBar, guidelines::AvoidDoubledLeadingTone,
        guidelines::KeepOneVoiceMoving
      ]
    end

    it "needs another voice and three notes to grade" do
      expect(tier(described_class, :gate)).to eq [guidelines::SetAgainstAnotherVoice, guidelines::MinimumNotes]
      expect(described_class.items_by_tier[:gate].last.config).to eq(minimum: 3)
    end

    it "does not ask for consonant downbeats, nor for the rest of the species' two-part craft" do
      species_only = HeadMusic::Style::Guides::SpeciesHarmony::INHERITED_HARMONIC_CRAFT -
        [guidelines::NoParallelPerfectOnDownbeats, guidelines::PreferImperfect]

      expect(guidelines_of(described_class) & species_only).to be_empty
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

    it "rejects an option it does not take" do
      expect { described_class.with(dotted_rhythms: true) }.to raise_error(ArgumentError, /dotted_rhythms/)
    end
  end

  describe "configured with imitation: and sequence:" do
    it "teaches the imitative opening beside its own rules, and leaves the rest alone" do
      configured = described_class.with(imitation: {})

      expect(tier(configured, :primary)).to eq [*tier(described_class, :primary), guidelines::ImitativeOpening]
      expect(configured.items_by_tier.slice(:gate, :secondary)).to eq described_class.items_by_tier.slice(:gate, :secondary)
    end

    it "teaches the sequence beside its own rules, and adds the limit on its length to the background" do
      configured = described_class.with(sequence: {})

      expect(tier(configured, :primary)).to eq [*tier(described_class, :primary), guidelines::SequentialPassage]
      expect(tier(configured, :secondary)).to eq [*tier(described_class, :secondary), guidelines::AvoidOverlongSequences]
      expect(configured.items_by_tier[:gate]).to eq described_class.items_by_tier[:gate]
    end

    it "asks for both at once, as neither free species guide could" do
      configured = described_class.with(imitation: {}, sequence: {})

      expect(tier(configured, :primary))
        .to eq [*tier(described_class, :primary), guidelines::ImitativeOpening, guidelines::SequentialPassage]
    end

    it "keeps BarCount last in the background" do
      configured = described_class.with(sequence: {}, bars: 8)

      expect(tier(configured, :secondary).last(2)).to eq [guidelines::AvoidOverlongSequences, guidelines::BarCount]
    end

    it "has the items it has unconfigured when neither is asked for" do
      expect(described_class.with(imitation: nil, sequence: nil).items_by_tier).to eq described_class.items_by_tier
    end

    it "asks with each guideline's defaults for an empty Hash" do
      configured = described_class.with(imitation: {}, sequence: {})

      expect([item_of(configured, guidelines::ImitativeOpening), item_of(configured, guidelines::SequentialPassage)])
        .to eq [guidelines::ImitativeOpening.with, guidelines::SequentialPassage.with]
    end

    context "with settings in each Hash" do
      let(:configured) do
        described_class.with(
          imitation: {offset: 1, kind: :tonal, transposition: :perfect_fifth, changes: [:inversion]},
          sequence: {statements: 4, offset: "whole", kind: :free, transposition: [2, 3], direction: :descending}
        )
      end

      it "passes the imitation settings to the imitative opening" do
        expect(item_of(configured, guidelines::ImitativeOpening).config)
          .to eq(offset: 1, kind: :tonal, transposition: [5], changes: [:inversion])
      end

      it "passes the sequence settings to the sequential passage" do
        expect(item_of(configured, guidelines::SequentialPassage).config).to eq(
          statements: 4, offset: HeadMusic::Rudiment::RhythmicDuration.get("whole"), kind: :free, transposition: [2, 3], direction: :descending
        )
      end
    end

    # A Hash read back from a JSON column has String keys.
    it "is the same guide whether a Hash's keys are Strings or Symbols" do
      from_strings = described_class.with(imitation: {"offset" => 1, "kind" => "tonal"}, sequence: {"statements" => 4, "limit" => 5})
      from_symbols = described_class.with(imitation: {offset: 1, kind: "tonal"}, sequence: {statements: 4, limit: 5})

      expect([from_strings == from_symbols, from_strings.hash == from_symbols.hash]).to eq [true, true]
      expect(from_strings.items_by_tier).to eq from_symbols.items_by_tier
    end

    it "is the same guide whether a setting's values are Strings or Symbols" do
      from_strings = described_class.with(imitation: {"kind" => "tonal", "transposition" => ["perfect_fifth"], "offset" => "half"})
      from_symbols = described_class.with(imitation: {kind: :tonal, transposition: [:perfect_fifth], offset: HeadMusic::Rudiment::RhythmicDuration.get("half")})

      expect([from_strings == from_symbols, from_symbols == from_strings, from_strings.hash == from_symbols.hash]).to eq [true, true, true]
    end

    it "holds its settings as the guideline reads them, leaving out those at their defaults" do
      configured = described_class.with(imitation: {kind: :tonal, transposition: [:perfect_fifth], changes: []}, sequence: {statements: 3, limit: 3})
      expect(configured.options).to eq(imitation: {kind: :tonal, transposition: [5]}, sequence: {})
    end

    it "survives a JSON round trip, a fraction of a bar included" do
      configured = described_class.with(imitation: {offset: Rational(1, 3), kind: :real}, sequence: {offset: Rational(1, 2), direction: :descending})
      stored = JSON.parse(JSON.generate(configured.options)).transform_keys(&:to_sym)

      expect(described_class.with(**stored)).to eq configured
    end

    it "reads String keys when asked for its items without .with" do
      items = described_class.items_by_tier(imitation: {"offset" => 1})

      expect(items[:primary].last.config).to include(offset: 1)
    end

    it "refuses a setting the guideline does not take, naming the Hash and the setting" do
      expect { described_class.with(imitation: {answer: :tonal}) }.to raise_error(ArgumentError, /imitation: takes .* not :answer/)
      expect { described_class.with(sequence: {"length" => 3}) }.to raise_error(ArgumentError, /sequence: takes .* not "length"/)
    end

    it "refuses a nil setting by name, as a YAML file with a bare null key would give" do
      expect { described_class.with(imitation: {nil => 1}) }.to raise_error(ArgumentError, /imitation: takes .* not nil/)
    end

    it "refuses a setting that belongs to the other Hash" do
      expect { described_class.with(imitation: {direction: :descending}) }.to raise_error(ArgumentError, /imitation: takes .* not :direction/)
      expect { described_class.with(imitation: {limit: 4}) }.to raise_error(ArgumentError, /imitation: takes .* not :limit/)
      expect { described_class.with(sequence: {changes: []}) }.to raise_error(ArgumentError, /sequence: takes .* not :changes/)
    end

    it "refuses a setting given as a String and as a Symbol" do
      expect { described_class.with(imitation: {"offset" => 1, :offset => 2}) }
        .to raise_error(ArgumentError, /imitation: gives offset as a String and as a Symbol/)
    end

    it "refuses a value that is not a Hash, naming the option" do
      expect { described_class.with(imitation: true) }.to raise_error(ArgumentError, /imitation: must be a Hash/)
      expect { described_class.with(sequence: 3) }.to raise_error(ArgumentError, /sequence: must be a Hash/)
    end

    it "leaves a setting's value to the guideline, which refuses what it cannot read" do
      expect { described_class.with(imitation: {kind: :strict}) }.to raise_error(ArgumentError, /kind:/)
      expect { described_class.with(sequence: {statements: 1}) }.to raise_error(ArgumentError, /statements:/)
    end

    it "is not changed by a Hash the caller changes after configuring" do
      imitation = {transposition: [5]}
      configured = described_class.with(imitation: imitation)
      imitation[:transposition] << 4
      imitation[:kind] = :tonal

      expect(configured).to eq described_class.with(imitation: {transposition: [5]})
    end

    it "says what it says unconfigured, the added items carrying their own instructions" do
      configured = described_class.with(imitation: {}, sequence: {})

      expect([configured.display_name, configured.instruction]).to eq [described_class.display_name, described_class.instruction]
    end

    describe "the limit on a sequence's length" do
      def limit_for(**sequence)
        item_of(described_class.with(sequence: sequence), guidelines::AvoidOverlongSequences)&.config
      end

      it "is the statements asked for, and never below three, when no limit is given" do
        expect([2, 3, 5].map { |statements| limit_for(statements: statements) }).to eq [{limit: 3}, {limit: 3}, {limit: 5}]
      end

      it "is the limit given, which may allow more statements than are asked for" do
        expect([limit_for(statements: 3, limit: 4), limit_for("limit" => 4)]).to eq [{limit: 4}, {limit: 4}]
      end

      it "may be as low as the statements asked for" do
        expect(limit_for(statements: 2, limit: 2)).to eq(limit: 2)
      end

      it "is no item at all for limit: nil, and the sequence is asked for all the same" do
        configured = described_class.with(sequence: {limit: nil})

        expect(tier(configured, :secondary)).to eq tier(described_class, :secondary)
        expect(tier(configured, :primary)).to include(guidelines::SequentialPassage)
      end

      it "refuses a limit below the statements asked for" do
        expect { described_class.with(sequence: {statements: 4, limit: 3}) }
          .to raise_error(ArgumentError, /sequence: a limit of 3 is below the 4 statements asked for/)
        expect { described_class.with(sequence: {limit: 2}) }.to raise_error(ArgumentError, /below the 3 statements/)
      end

      it "leaves a limit that is no Integer to the guideline" do
        expect { described_class.with(sequence: {limit: "4"}) }.to raise_error(ArgumentError, /limit: must be an Integer/)
      end

      it "is not passed to the sequence guideline" do
        configured = described_class.with(sequence: {limit: 4})

        expect(item_of(configured, guidelines::SequentialPassage)).to eq guidelines::SequentialPassage.with
      end
    end

    describe "through the composite guide" do
      let(:eighteenth_century) { HeadMusic::Style::Guide.get!("eighteenth_century_counterpoint") }
      let(:imitation) { {offset: 1, kind: :tonal} }
      let(:sequence) { {statements: 3, direction: :descending} }
      let(:configured) { eighteenth_century.with(imitation: imitation, sequence: sequence) }

      it "passes both Hashes to the harmony guide and neither to the melody guide" do
        expect(configured.guides).to eq [
          HeadMusic::Style::Guides::EighteenthCenturyMelody,
          described_class.with(imitation: imitation, sequence: sequence)
        ]
      end

      it "reads String keys inside each Hash" do
        from_strings = eighteenth_century.with(
          imitation: {"offset" => 1, "kind" => :tonal}, sequence: {"statements" => 3, "direction" => :descending}
        )

        expect(from_strings).to eq configured
      end

      it "refuses a String for the name of an option, as it did" do
        expect { eighteenth_century.with("imitation" => {}) }.to raise_error(ArgumentError, /takes no option: imitation/)
      end

      it "keeps its name and instruction" do
        expect([configured.display_name, configured.instruction])
          .to eq ["Eighteenth Century Counterpoint", eighteenth_century.instruction]
      end
    end
  end

  # Subject and answer at the octave in bars 1 to 3, then a model of four
  # notes stated three times, each a step lower, in bars 4 to 6.
  context "with a passage that opens in imitation and holds a sequence" do
    let(:invention) { described_class.with(imitation: {}, sequence: {}) }
    let(:subject_line) { "c d e f|g2 e2|b a b c'|a f g a|g e f g|f d e f|e f e d|c4|]" }
    let(:answer_line) { "z4|C D E F|G2 E2|F4|E4|D4|G,4|C4|]" }
    let(:flow) { flow_for(subject_line, answer_line) }

    it "grades both voices perfectly" do
      expect(flow.voices.map { |voice| invention.assess(voice).fitness }).to eq [1.0, 1.0]
    end

    it "grades both perfectly under the composite guide configured the same way" do
      composite = HeadMusic::Style::Guide.get!("eighteenth_century_counterpoint").with(imitation: {}, sequence: {})

      expect(flow.voices.map { |voice| composite.assess(voice).fitness }).to eq [1.0, 1.0]
    end

    it "grades the opening against the kind of answer asked for" do
      tonal = described_class.with(imitation: {kind: :tonal}, sequence: {})

      expect(flow.voices.map { |voice| marked_guidelines(tonal, voice) }).to eq [[guidelines::ImitativeOpening]] * 2
    end

    it "grades the sequence against the direction asked for" do
      ascending = described_class.with(imitation: {}, sequence: {direction: :ascending})

      expect(flow.voices.map { |voice| marked_guidelines(ascending, voice) }).to eq [[guidelines::SequentialPassage]] * 2
    end

    context "when the answer is rewritten" do
      let(:flow) { flow_for(subject_line, "z4|C G, C G,|G2 E2|F4|E4|D4|G,4|C4|]") }

      it "marks the opening alone, in both voices" do
        expect(flow.voices.map { |voice| marked_guidelines(invention, voice) }).to eq [[guidelines::ImitativeOpening]] * 2
      end

      it "marks nothing unconfigured" do
        expect(flow.voices.map { |voice| described_class.assess(voice).fitness }).to eq [1.0, 1.0]
      end
    end

    context "when the restatements are rewritten" do
      let(:flow) { flow_for("c d e f|g2 e2|b a b c'|a f g a|g e g c'|b a g f|e f e d|c4|]", answer_line) }

      it "marks the missing sequence alone, in both voices" do
        expect(flow.voices.map { |voice| marked_guidelines(invention, voice) }).to eq [[guidelines::SequentialPassage]] * 2
      end

      it "marks nothing unconfigured" do
        expect(flow.voices.map { |voice| described_class.assess(voice).fitness }).to eq [1.0, 1.0]
      end
    end

    context "when the model is stated four times" do
      let(:flow) do
        flow_for(
          "c d e f|g2 e2|b g e' c'|c' a b c'|b g a b|a f g a|g e f g|f a g B|c4|]",
          "z4|C D E F|G2 E2|A4|G4|F4|E4|D2 G,2|C4|]"
        )
      end

      it "marks the voice that carries the sequence as overlong, and nothing else" do
        expect(flow.voices.map { |voice| marked_guidelines(invention, voice) }).to eq [[guidelines::AvoidOverlongSequences], []]
      end

      it "marks nothing when the limit is raised, left out, or follows the statements asked for" do
        allowing = [{limit: 4}, {limit: nil}, {statements: 4}].map { |sequence| described_class.with(imitation: {}, sequence: sequence) }

        expect(allowing.flat_map { |guide| flow.voices.flat_map { |voice| marked_guidelines(guide, voice) } }).to be_empty
      end
    end
  end

  context "with two voices, neither a cantus firmus, and a dissonance on a strong beat that resolves" do
    it "grades both voices perfectly" do
      expect(resolved.voices.map { |voice| described_class.assess(voice).fitness }).to eq [1.0, 1.0]
    end

    it "grades both perfectly under the composite guide" do
      composite = HeadMusic::Style::Guide.get!("eighteenth_century_counterpoint")

      expect(resolved.voices.map { |voice| composite.assess(voice).fitness }).to eq [1.0, 1.0]
    end
  end

  context "with the same passage and the dissonance left by leap" do
    it "marks the dissonance treatment alone, in the voice that leapt" do
      expect(unresolved.voices.map { |voice| marked_guidelines(described_class, voice) })
        .to eq [[guidelines::EighteenthCenturyDissonanceTreatment], []]
    end

    it "grades lower without ending the grade" do
      fitness = described_class.assess(unresolved.voices.first).fitness

      expect(fitness).to be_between(0.5, 0.99)
    end
  end

  context "with a passage that is too short for the length asked" do
    it "marks the length in the background" do
      expect(marked_guidelines(described_class.with(bars: 8..12), resolved.voices.first)).to eq [guidelines::BarCount]
    end
  end

  context "with a passage that closes without the bass moving from the fifth degree" do
    let(:flow) { flow_for("e2 f g|e d c B|c4|]", "C E C2|C F E D|C4|]") }

    it "marks the cadence in both voices" do
      expect(flow.voices.map { |voice| marked_guidelines(described_class, voice) })
        .to eq [[guidelines::AuthenticCadence], [guidelines::AuthenticCadence]]
    end
  end
end
