require "spec_helper"

describe HeadMusic::Style::Guides::Base do
  guides = HeadMusic::Style::Guides

  # The registry is the enumeration now: entries are guide classes, the six
  # preconfigured contour guides, and the two configurations of free species
  # harmony, so the counts cover both kinds uniformly.
  entries = HeadMusic::Style::Guide.all
  melodic_guides = entries.select { |entry| entry.category == :melody }
  harmonic_guides = entries.select { |entry| entry.category == :harmony }

  it "recognizes nineteen melodic guides" do
    expect(melodic_guides.length).to eq 19
  end

  it "recognizes twelve harmonic guides" do
    expect(harmonic_guides.length).to eq 12
  end

  # Guards the explicit registry list against drift when a guide class is added.
  # A concrete guide is a Base subclass whose items_by_tier takes no keyword
  # arguments (excluding ContourMelody, which requires configuration) and
  # whose lists resolve without raising the ArgumentError an abstract base
  # (SpeciesMelody, SpeciesHarmony) raises for declaring no tiers at all.
  # PermissiveGuide, which guide_assessment_spec.rb injects into the namespace
  # at load, is excluded too: it does not descend from Base.
  def concrete_guide_class?(klass)
    return false unless klass.is_a?(Class) && klass < HeadMusic::Style::Guides::Base
    return false unless klass.method(:items_by_tier).parameters.empty?

    klass.guide_items
    true
  rescue ArgumentError
    false
  end

  # Recursive, because the registry holds three shapes: a guide class, a
  # Configured wrapping one, and a CompositeGuide holding several of either.
  def guide_classes_in(entry)
    return [entry] if entry.is_a?(Class)
    return entry.guides.flat_map { |member| guide_classes_in(member) } if entry.composite?

    [entry.guide_class]
  end

  it "registers every guide class that declares its own tiers" do
    classes = guides.constants.map { |const| guides.const_get(const) }.select { |klass| concrete_guide_class?(klass) }
    registered = entries.flat_map { |entry| guide_classes_in(entry) }.uniq
    expect(classes - registered).to be_empty
  end

  it "round-trips every registered key" do
    expect(entries.map { |entry| HeadMusic::Style::Guide.get(entry.key) }).to eq entries
  end

  # a core guideline may appear bare or wrapped with preset options via .with(...)
  def enforced_by?(guide_items, guideline_class)
    guide_items.any? do |rule|
      rule == guideline_class ||
        (rule.is_a?(HeadMusic::Style::GuideItem) && rule.guideline == guideline_class)
    end
  end

  # The eighteenth-century guides are not species guides. Bach's lines break
  # the melodic core on purpose, and the style's accented dissonance and its
  # cadence contradict the harmonic core, so each holds only rules with a
  # source of their own. The two lists written out below keep this exemption
  # from hiding a dropped rule.
  eighteenth_century = %w[eighteenth_century_melody eighteenth_century_harmony]

  melodic_guides.reject { |guide| eighteenth_century.include?(guide.key) }.each do |guide|
    it "#{guide.key} enforces the melodic core" do
      unenforced = guides::SpeciesMelody::MELODIC_CORE.reject { |core| enforced_by?(guide.guide_items, core) }
      expect(unenforced).to be_empty
    end
  end

  # The harmonic core measures every pair of voices alike, and three voices are
  # not three pairs: a fourth is consonant between the upper voices, similar
  # motion into a fifth is allowed an inner voice, and imperfect consonances are
  # to predominate between the outer voices only. The three-part guide holds
  # rules of the chord in the core's place, written out below.
  without_harmonic_core = eighteenth_century + %w[three_part_first_species_harmony]

  harmonic_guides.reject { |guide| without_harmonic_core.include?(guide.key) }.each do |guide|
    it "#{guide.key} enforces the harmonic core" do
      unenforced = guides::SpeciesHarmony::HARMONIC_CORE.reject { |core| enforced_by?(guide.guide_items, core) }
      expect(unenforced).to be_empty
    end
  end

  # Written out rather than derived, and deliberately redundant with the two
  # core-enforcement loops above. Rewriting seven guides through a partitioner
  # can drop a rule and still produce a plausible grade, and the loops only ask
  # that the cores are present -- not that nothing else went missing. These are
  # the sets as they stood before the harmonic demotion, plus the diminution
  # core the combined guide had been missing.
  describe "the harmony guides hold the rules they held" do
    expected = {
      "first_species_harmony" => %w[
        ApproachPerfectionContrarily AvoidCrossingVoices AvoidOverlappingVoices ConsonantDownbeats
        MinimumNotes NoParallelPerfectOnDownbeats NoUnisonsInMiddle OneToOne PreferContraryMotion
        PreferImperfect SetAgainstAnotherVoice
      ],
      # Of the harmonic core it keeps the three that hold of any pair: crossing,
      # overlapping, and parallel perfect consonances.
      "three_part_first_species_harmony" => %w[
        AvoidCrossRelations AvoidCrossingVoices AvoidDoubledLeadingTone AvoidOpenFifthChords
        AvoidOverlappingVoices AvoidTripledTones ConsonantChords FrameWithTonicChords
        KeepUpperVoicesWithinOctave LeadingToneCadence LimitConsecutiveIncompleteChords LimitOuterVoiceSpacing
        LimitParallelImperfectConsonances LimitSimilarMotionToPerfection MinimumNotes
        NoParallelPerfectOnDownbeats NoUnisonsInMiddle PreferImperfectOuterIntervals SetAgainstAnotherVoice
        VoiceCount
      ],
      "second_species_harmony" => %w[
        ApproachPerfectionContrarily AvoidCrossingVoices AvoidOverlappingVoices ConsonantDownbeats
        MinimumNotes NoParallelPerfectAcrossBarline NoParallelPerfectOnDownbeats NoStrongBeatUnisons
        PreferContraryMotion PreferImperfect SetAgainstAnotherVoice WeakBeatDissonanceTreatment
      ],
      "third_species_harmony" => %w[
        ApproachPerfectionContrarily AvoidCrossingVoices AvoidOverlappingVoices BeginCambiataOnDownbeat
        ConsonantDownbeats ContinueAfterDoubleNeighbor MinimumNotes NoParallelPerfectAcrossBarline
        NoParallelPerfectOnDownbeats NoStrongBeatUnisons PreferContraryMotion PreferImperfect
        SetAgainstAnotherVoice ThirdSpeciesDissonanceTreatment
      ],
      "third_species_triple_meter_harmony" => %w[
        ApproachPerfectionContrarily AvoidCrossingVoices AvoidOverlappingVoices ConsonantDownbeats
        MinimumNotes NoParallelPerfectAcrossBarline NoParallelPerfectOnDownbeats NoStrongBeatUnisons
        PreferContraryMotion PreferImperfect SetAgainstAnotherVoice TripleMeterDissonanceTreatment
      ],
      "fourth_species_harmony" => %w[
        ApproachPerfectionContrarily AvoidCrossingVoices AvoidOverlappingVoices ConsonantDownbeats
        MinimumNotes NoParallelPerfectOnDownbeats NoParallelPerfectWithSyncopation NoStrongBeatUnisons
        PreferContraryMotion PreferImperfect SecondSpeciesBreak SetAgainstAnotherVoice SuspensionTreatment
      ],
      # The two diminution rules are the only addition anywhere in this change.
      "first_three_species_harmony" => %w[
        ApproachPerfectionContrarily AvoidCrossingVoices AvoidOverlappingVoices BeginCambiataOnDownbeat
        ConsonantDownbeats ContinueAfterDoubleNeighbor FloridDissonanceTreatment MinimumNotes
        NoParallelPerfectAcrossBarline NoParallelPerfectOnDownbeats NoStrongBeatUnisons PreferContraryMotion
        PreferImperfect SetAgainstAnotherVoice
      ],
      "fifth_species_harmony" => %w[
        ApproachPerfectionContrarily AvoidCrossingVoices AvoidOverlappingVoices BeginCambiataOnDownbeat
        ConsonantDownbeats ContinueAfterDoubleNeighbor EmbellishedSuspensionTreatment
        FloridDissonanceTreatment MinimumNotes NoParallelPerfectAcrossBarline NoParallelPerfectOnDownbeats
        NoParallelPerfectWithSyncopation NoStrongBeatUnisons PreferContraryMotion PreferImperfect
        SetAgainstAnotherVoice
      ],
      # Free species adds its own three rules to the inherited craft, and
      # BarCount only when a length is configured.
      "free_species_harmony" => %w[
        ApproachPerfectionContrarily AvoidCrossingVoices AvoidOverlappingVoices BeginCambiataOnDownbeat
        ClausulaVera ConsonantDownbeats ContinueAfterDoubleNeighbor FreeDissonanceTreatment IndependentTextures
        MinimumNotes NoParallelPerfectAcrossBarline NoParallelPerfectOnDownbeats
        NoParallelPerfectWithSyncopation NoStrongBeatUnisons PreferContraryMotion PreferImperfect
        SetAgainstAnotherVoice
      ],
      "free_species_with_imitation_harmony" => %w[
        ApproachPerfectionContrarily AvoidCrossingVoices AvoidOverlappingVoices BeginCambiataOnDownbeat
        ClausulaVera ConsonantDownbeats ContinueAfterDoubleNeighbor FreeDissonanceTreatment ImitativeOpening
        IndependentTextures MinimumNotes NoParallelPerfectAcrossBarline NoParallelPerfectOnDownbeats
        NoParallelPerfectWithSyncopation NoStrongBeatUnisons PreferContraryMotion PreferImperfect
        SetAgainstAnotherVoice
      ],
      "free_species_with_sequence_harmony" => %w[
        ApproachPerfectionContrarily AvoidCrossingVoices AvoidOverlappingVoices AvoidOverlongSequences
        BeginCambiataOnDownbeat ClausulaVera ConsonantDownbeats ContinueAfterDoubleNeighbor FreeDissonanceTreatment
        IndependentTextures MinimumNotes NoParallelPerfectAcrossBarline NoParallelPerfectOnDownbeats
        NoParallelPerfectWithSyncopation NoStrongBeatUnisons PreferContraryMotion PreferImperfect
        SequentialPassage SetAgainstAnotherVoice
      ],
      "eighteenth_century_harmony" => %w[
        AuthenticCadence AvoidDirectPerfectConsonances AvoidDoubledLeadingTone AvoidParallelPerfectWithinBar
        EighteenthCenturyDissonanceTreatment KeepOneVoiceMoving MinimumNotes
        NoParallelPerfectOnDownbeats PreferImperfect SetAgainstAnotherVoice
      ]
    }.freeze

    harmonic_guides.each do |guide|
      it "#{guide.key} grades exactly the rules it is meant to" do
        names = guide.guide_items.map { |item| item.guideline.name.split("::").last }.sort

        expect(names).to eq expected.fetch(guide.key)
      end
    end
  end

  it "eighteenth_century_melody grades exactly the rules it is meant to" do
    names = guides::EighteenthCenturyMelody.guide_items.map { |item| item.guideline.name.split("::").last }.sort

    expect(names).to eq %w[AllowEighteenthCenturyRhythmicValues AvoidAugmentedSeconds AvoidConsecutiveLargeLeaps EndOnTonic
      MinimumNotes OutlineChordsWithLeaps]
  end

  # The demotion: a harmony guide weighs what it teaches above the two-part
  # craft it inherits, so a member of the harmonic cores sits in a primary tier
  # only where SpeciesHarmony::HARMONIC_CRAFT_PROMOTIONS says so -- and every
  # guide must still teach a rule of its own that is not inherited craft.
  #
  # Three ways an unrecorded promotion could slip in, and an example closing
  # each.
  #
  # The per-guide loop closes two of them with match_array rather than
  # be_empty: a guide promoting an inherited rule it has not registered fails,
  # and so does a guide registering a promotion it has not declared. Six of its
  # seven examples assert an empty set, which is the "unchanged everywhere else"
  # half of the policy.
  #
  # The third is a promotion added to both sides at once, which a purely derived
  # loop would greet as consistent. Only a literal here catches that, so the
  # register is pinned by hand: adding an exception means editing this spec and
  # saying why.
  describe "the harmonic cores are background" do
    inherited = guides::SpeciesHarmony::INHERITED_HARMONIC_CRAFT
    promotions = guides::SpeciesHarmony::HARMONIC_CRAFT_PROMOTIONS

    it "records exactly one promotion, in first species" do
      expect(promotions).to eq(
        "first_species_harmony" => [HeadMusic::Style::Guidelines::NoParallelPerfectOnDownbeats]
      )
    end

    harmonic_guides.each do |guide|
      it "#{guide.key} promotes exactly the inherited craft it registers" do
        promoted = guide.items_by_tier[:primary].map(&:guideline) & inherited

        expect(promoted).to match_array promotions.fetch(guide.key, [])
      end

      it "#{guide.key} teaches at least one rule of its own" do
        own = guide.items_by_tier[:primary].map(&:guideline) - inherited

        expect(own).not_to be_empty
      end
    end
  end

  # A guide that is all background has no subject, and grading it 1.0 in silence
  # is the "nothing to find fault in" confusion. A gate-only guide falls to the
  # same check, deliberately.
  #
  # Verified in two layers here; the third is the gem failing to load at all,
  # which is the guard that actually matters. ContourMelody is safe by keyword
  # signature -- its items_by_tier always passes a primary -- and cannot be
  # checked through .guide_items, which raises "missing keyword: :contour" by
  # design.
  describe "a guide with no primary items" do
    it "is not among the registered guides" do
      without_primary = entries.reject { |entry| entry.items_by_tier[:primary].any? }.map(&:key)

      expect(without_primary).to be_empty
    end

    # Named through stub_const before the body runs, because the raise reads the
    # class name and an anonymous class would leave it empty.
    def declare_all_background
      stub_const("HeadMusic::Style::Guides::AllBackground", Class.new(HeadMusic::Style::Guides::Base)).tap do |klass|
        klass.class_eval do
          gate_items(HeadMusic::Style::Guidelines::MinimumNotes.with(3))
          secondary_items(HeadMusic::Style::Guidelines::Diatonic)
        end
      end
    end

    it "raises, naming the guide and what it did declare" do
      expect { declare_all_background.guide_items }.to raise_error(
        ArgumentError, /AllBackground declares no primary guide items.*Diatonic/m
      )
    end

    it "keeps the older message for a guide that declares nothing at all" do
      klass = stub_const("HeadMusic::Style::Guides::Empty", Class.new(guides::Base))

      expect { klass.guide_items }.to raise_error(ArgumentError, /Empty declares no guide items/)
    end
  end

  describe "one guideline at more than one setting" do
    let(:minimum_notes) { HeadMusic::Style::Guidelines::MinimumNotes }

    def declare(name, &declarations)
      stub_const("HeadMusic::Style::Guides::#{name}", Class.new(described_class)).tap { |klass| klass.class_eval(&declarations) }
    end

    it "is not found in the rubric of any registered guide" do
      repeating = entries.select { |entry|
        entry.items_by_tier.values_at(:primary, :secondary).flatten.map(&:guideline).tally.values.any? { |count| count > 1 }
      }.map(&:key)

      expect(repeating).to be_empty
    end

    context "when the settings are in the primary and secondary tiers" do
      let(:guide) do
        declare("TwoMinimums") {
          primary_items(HeadMusic::Style::Guidelines::MinimumNotes.with(8))
          secondary_items(HeadMusic::Style::Guidelines::MinimumNotes.with(5))
        }
      end

      it "raises, naming the guide and both settings" do
        expect { guide.guide_items }.to raise_error(
          ArgumentError, /TwoMinimums grades one guideline at more than one setting: .*minimum=>8.* and .*minimum=>5/
        )
      end
    end

    it "raises within one tier" do
      guide = declare("TwoMinimumsTaught") {
        primary_items(HeadMusic::Style::Guidelines::MinimumNotes.with(8), HeadMusic::Style::Guidelines::MinimumNotes.with(10))
      }

      expect { guide.guide_items }.to raise_error(ArgumentError, /more than one setting/)
    end

    it "lets a gate ask the guideline a question of its own" do
      guide = declare("GatedMinimum") {
        gate_items(HeadMusic::Style::Guidelines::MinimumNotes.with(3))
        primary_items(HeadMusic::Style::Guidelines::MinimumNotes.with(8))
      }

      expect(guide.guide_items.map(&:guideline)).to eq [minimum_notes, minimum_notes]
    end
  end

  describe "class-level identity" do
    it "derives a key from the demodulized class name" do
      expect(guides::SalzerSchachterCantusFirmus.key).to eq "salzer_schachter_cantus_firmus"
    end

    it "derives a display name from the key" do
      expect(guides::FirstSpeciesHarmony.display_name).to eq "First Species Harmony"
    end

    it "leaves the category undeclared on the base class" do
      expect(described_class.category).to be_nil
    end

    it "declares melody on the melodic marker" do
      expect(guides::SpeciesMelody.category).to eq :melody
    end

    it "declares harmony on the harmonic marker" do
      expect(guides::SpeciesHarmony.category).to eq :harmony
    end
  end

  describe "tier readers" do
    # .ruleset used to read the guide's own frozen ruleset constant, pinning
    # that it was the constant rather than a copy. The tier readers are
    # memoized instead of constants, so the equivalent property is that
    # repeated calls return the same frozen array, not a freshly built one.
    it "memoize the same frozen list across calls, not a fresh one" do
      guide = guides::FuxCantusFirmus
      gate, primary, secondary = guide.gate_items, guide.primary_items, guide.secondary_items

      expect(guide.gate_items).to be gate
      expect(guide.primary_items).to be primary
      expect(guide.secondary_items).to be secondary
    end
  end

  describe ".assess_flow" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\nV:1\nc | d | e | d | c |]\nV:2\nC | G | A | G | C |]\n") }

    it "assesses the guide for the flow's written voices" do
      assessment = guides::EighteenthCenturyHarmony.assess_flow(flow)

      expect(assessment).to be_a(HeadMusic::Style::FlowAssessment)
      expect([assessment.guide, assessment.flow, assessment.voices]).to eq [guides::EighteenthCenturyHarmony, flow, flow.voices]
    end

    it "passes the named voices through" do
      expect(guides::EighteenthCenturyHarmony.assess_flow(flow, voices: [flow.voices.last]).voices).to eq [flow.voices.last]
    end

    it "assesses every item for the flow" do
      items = guides::EighteenthCenturyHarmony.assess_flow_items(flow, voices: flow.voices)

      expect(items.map(&:guide_item)).to eq guides::EighteenthCenturyHarmony.guide_items
      expect(items.map(&:voices)).to all(eq flow.voices)
    end
  end

  describe ".with" do
    it "pairs a guide class with configuration" do
      expect(guides::FuxCantusFirmus.with).to be_a(guides::Configured)
    end

    # The raise blocks contain no analyze: a spec that configured and then
    # analyzed would pass on a guide that deferred the failure to grading time,
    # which is the thing being ruled out.
    it "rejects an option on a guide that takes no configuration" do
      expect { guides::FuxCantusFirmus.with(bogus: 1) }.to raise_error(ArgumentError, /bogus/)
    end

    it "names the guide that took no configuration" do
      expect { guides::FuxCantusFirmus.with(bogus: 1) }.to raise_error(/FuxCantusFirmus takes no configuration/)
    end

    it "names the guide, the option, and what it does take when the guide is configurable" do
      expect { guides::FreeSpeciesMelody.with(doted_rhythms: true) }.to raise_error(
        ArgumentError, /FreeSpeciesMelody does not take :doted_rhythms\. It takes: :dotted_rhythms/
      )
    end

    [guides::ContourMelody, guides::FreeSpeciesMelody, guides::FreeSpeciesHarmony, guides::EighteenthCenturyHarmony].each do |guide|
      it "names #{guide.key} when it is handed an unknown option" do
        expect { guide.with(bogus: 1) }.to raise_error(ArgumentError, /#{guide.name} does not take :bogus/)
      end
    end
  end

  describe "a guide that takes whatever options it is given" do
    let(:guide) do
      stub_const("HeadMusic::Style::Guides::TakesAnything", Class.new(described_class) {
        def self.items_by_tier(**options)
          normalize(primary: [HeadMusic::Style::Guidelines::MinimumNotes.with(options.fetch(:length, 4))])
        end
      })
    end

    it "is configured with an option the signature does not name" do
      expect(guide.with(length: 6).guide_items).to eq [HeadMusic::Style::Guidelines::MinimumNotes.with(6)]
    end
  end

  # The shape a consumer's subclass takes: its own keywords, handed on.
  describe "a guide that overrides .with and hands its options on" do
    let(:guide) do
      stub_const("HeadMusic::Style::Guides::OwnWith", Class.new(described_class) {
        def self.with(length: 4) = super(length: Integer(length))

        def self.items_by_tier(length:)
          normalize(primary: [HeadMusic::Style::Guidelines::MinimumNotes.with(length)])
        end
      })
    end

    it "is configured through its own signature" do
      expect(guide.with(length: "6")).to configured_guide(guide, length: 6)
    end

    it "is equal to another built from an equal configuration" do
      expect(guide.with(length: "6")).to eq guide.with(length: 6)
    end
  end

  describe "a guide that requires an option" do
    let(:guide) do
      stub_const("HeadMusic::Style::Guides::NeedsLength", Class.new(described_class) {
        def self.items_by_tier(length:)
          normalize(primary: [HeadMusic::Style::Guidelines::MinimumNotes.with(length)])
        end
      })
    end
    let(:voice) { HeadMusic::Content::Voice.new }
    let(:flow) { HeadMusic::Content::Flow.new(key_signature: "C major") }
    let(:message) { /NeedsLength requires configuration\. Use .*NeedsLength\.with\(length: \.\.\.\)/ }

    it "refuses to assess a voice unconfigured, naming the guide and the option" do
      expect { guide.assess(voice) }.to raise_error(ArgumentError, message)
    end

    it "refuses to hand over the items it would grade a voice with" do
      expect { guide.assess_items(voice) }.to raise_error(ArgumentError, message)
    end

    it "refuses to assess a flow unconfigured" do
      expect { guide.assess_flow(flow) }.to raise_error(ArgumentError, message)
    end

    it "refuses to hand over the items it would grade a flow with" do
      expect { guide.assess_flow_items(flow, voices: []) }.to raise_error(ArgumentError, message)
    end

    it "refuses a configuration that leaves the option out" do
      expect { guide.with }.to raise_error(ArgumentError, message)
    end

    it "assesses once configured" do
      expect(guide.with(length: 4).assess(voice).fitness).to be < 1
    end
  end
end
