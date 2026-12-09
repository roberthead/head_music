require "spec_helper"

describe HeadMusic::Style::Guides::CompositeGuide do
  subject(:guide) { HeadMusic::Style::Guide.get!("first_species") }

  let(:melody) { HeadMusic::Style::Guides::FirstSpeciesMelody }
  let(:harmony) { HeadMusic::Style::Guides::FirstSpeciesHarmony }

  describe "the registered composites" do
    # Spelled out rather than derived, for the reason guide_spec gives about
    # published keys: which two guides make up a species is the claim, and a
    # derivation would restate the registry instead of checking it.
    expected_members = {
      "first_species" => %w[first_species_melody first_species_harmony],
      "second_species" => %w[second_species_melody second_species_harmony],
      "third_species" => %w[third_species_melody third_species_harmony],
      "third_species_triple_meter" => %w[third_species_triple_meter_melody third_species_triple_meter_harmony],
      "fourth_species" => %w[fourth_species_melody fourth_species_harmony],
      "fifth_species" => %w[fifth_species_melody fifth_species_harmony],
      "first_three_species" => %w[first_three_species_melody first_three_species_harmony],
      "three_part_first_species" => %w[three_part_first_species_melody three_part_first_species_harmony],
      "free_species" => %w[free_species_melody free_species_harmony],
      "free_species_with_imitation" => %w[free_species_melody free_species_with_imitation_harmony],
      "free_species_with_sequence" => %w[free_species_melody free_species_with_sequence_harmony],
      "eighteenth_century_counterpoint" => %w[eighteenth_century_melody eighteenth_century_harmony]
    }

    expected_members.each do |key, member_keys|
      it "resolves #{key} to its melody and harmony guides" do
        composite = HeadMusic::Style::Guide.get!(key)

        expect(composite).to be_a described_class
        expect(composite.guides.map(&:key)).to eq member_keys
      end
    end

    it "registers these composites and no more" do
      composites = HeadMusic::Style::Guide.all.select(&:composite?)

      expect(composites.map(&:key)).to match_array expected_members.keys
    end
  end

  describe "standing in for a guide class" do
    its(:composite?) { is_expected.to be true }
    its(:key) { is_expected.to eq "first_species" }
    its(:display_name) { is_expected.to eq "First Species" }
    its(:instruction) { is_expected.to be_a(String).and include("cantus firmus") }

    it "assesses through CompositeAssessment rather than GuideAssessment" do
      expect(guide.assess(HeadMusic::Content::Voice.new)).to be_a HeadMusic::Style::CompositeAssessment
    end

    it "assesses a flow through FlowAssessment, a melody for the written voice and the harmony once" do
      example = fux_first_species_examples[7]
      assessment = guide.assess_flow(example.flow)

      expect(assessment).to be_a HeadMusic::Style::FlowAssessment
      expect(assessment.assessments.map(&:guide)).to eq [melody, harmony]
      expect(assessment.voices).to eq [example.counterpoint_voice]
    end

    it "reports its members' findings from assess_items, in member order" do
      voice = fux_first_species_examples[7].counterpoint_voice
      # By value: a GuideItemAssessment is a fresh object per call and has no
      # equality of its own, so identity would compare two correct lists as
      # different and print both in full.
      graded = ->(items) { items.map { |item| [item.guide_item, item.tier, item.fitness] } }

      expect(graded.call(guide.assess_items(voice)))
        .to eq graded.call(melody.assess_items(voice)) + graded.call(harmony.assess_items(voice))
    end
  end

  describe "#category and #categories" do
    # A composite spans its members rather than claiming one category, which is
    # why categories exists on every guide and not only on this one.
    its(:category) { is_expected.to be_nil }
    its(:categories) { is_expected.to eq %i[melody harmony] }
  end

  describe "#guide_items" do
    # For display, not for grading. The members share MinimumNotes.with(3) --
    # GuideItem equality is by value -- so the union collapses by one, while a
    # fully graded composite still reports 27 item assessments because each
    # member assesses that gate itself. The asymmetry is the design.
    it "deduplicates the gate its members share" do
      expect(melody.guide_items.length + harmony.guide_items.length).to eq 27
      expect(guide.guide_items.length).to eq 26
    end

    it "reports more assessments than items, because each member gates itself" do
      voice = fux_first_species_examples[7].counterpoint_voice

      expect(guide.assess(voice).guide_item_assessments.length).to eq 27
    end

    it "is resolved at construction, so a frozen composite never memoizes late" do
      expect(guide.instance_variable_defined?(:@guide_items)).to be true
      expect(guide).to be_frozen
    end
  end

  describe "#items_by_tier" do
    it "deduplicates within a tier rather than across the whole list" do
      expect(guide.items_by_tier[:gate].length).to eq 2
      expect(guide.items_by_tier[:gate]).to include configured(HeadMusic::Style::Guidelines::MinimumNotes, minimum: 3)
    end

    it "declares every tier its members declare" do
      HeadMusic::Style::Guides::Base::TIERS.each do |tier|
        expect(guide.items_by_tier[tier]).to be_an(Array)
      end
    end
  end

  describe "equality" do
    let(:same) { described_class.new([melody, harmony]) }
    let(:different) { described_class.new([melody, HeadMusic::Style::Guides::SecondSpeciesHarmony]) }

    it "is equal by members" do
      expect(same).to eq guide
      expect(same).to eql guide
      expect(same.hash).to eq guide.hash
    end

    it "differs when its members differ" do
      expect(different).not_to eq guide
    end

    # key_for is REGISTRY.key(guide), which compares by ==, so an equal
    # composite built by hand finds the registered one's key.
    it "lets an equal composite find the registered key" do
      expect(same.key).to eq "first_species"
    end
  end

  describe "an unregistered composite" do
    subject(:guide) { described_class.new([melody, HeadMusic::Style::Guides::SecondSpeciesHarmony]) }

    its(:key) { is_expected.to be_nil }

    it "borrows its members' names rather than claiming a key that resolves elsewhere" do
      expect(guide.display_name).to eq "#{melody.display_name} + #{HeadMusic::Style::Guides::SecondSpeciesHarmony.display_name}"
    end

    it "borrows its members' instructions" do
      expect(guide.instruction).to include melody.instruction
    end
  end

  describe "construction" do
    it "refuses a single guide, which needs no composite" do
      expect { described_class.new([melody]) }
        .to raise_error(ArgumentError, /grades more than one guide/)
    end

    # At depth two, `assessments` would have to mean both the members fitness
    # divides by and the leaves a consumer walks, and those stop being one list.
    it "refuses to hold another composite" do
      expect { described_class.new([guide, melody]) }
        .to raise_error(ArgumentError, /cannot hold another composite/)
    end
  end

  describe "#with" do
    let(:free_species) { HeadMusic::Style::Guide.get!("free_species") }
    let(:configured) { free_species.with(dotted_rhythms: true, bars: 8..12) }

    it "routes each option to the member that takes it" do
      expect(configured.guides).to eq [
        HeadMusic::Style::Guides::FreeSpeciesMelody.with(dotted_rhythms: true),
        HeadMusic::Style::Guides::FreeSpeciesHarmony.with(bars: 8..12)
      ]
    end

    it "leaves a member alone when no option is its own" do
      expect(free_species.with(bars: 8).guides.first).to be HeadMusic::Style::Guides::FreeSpeciesMelody
    end

    it "raises for an option no member takes, naming it" do
      expect { free_species.with(contour: :arch) }.to raise_error(ArgumentError, /takes no option: contour/)
    end

    it "keeps the registered guide's display name and instruction" do
      expect([configured.display_name, configured.instruction]).to eq [free_species.display_name, free_species.instruction]
    end

    # So Guide.get(key) never hands back the unconfigured guide in its place.
    it "has no key, as a configured guide has none" do
      expect(configured.key).to be_nil
    end

    context "when compared with the same members composed directly" do
      let(:direct) do
        described_class.new(
          HeadMusic::Style::Guides::FreeSpeciesMelody.with(dotted_rhythms: true),
          HeadMusic::Style::Guides::FreeSpeciesHarmony.with(bars: 8..12)
        )
      end

      it "is equal, whatever it was configured from" do
        expect([configured == direct, configured.hash == direct.hash]).to eq [true, true]
      end

      it "differs only in the name it displays" do
        expect(direct.display_name).to eq "Free Species Melody + Free Species Harmony"
      end
    end

    it "layers a second configuration over the first" do
      expect(configured.with(bars: 10).guides.last).to eq HeadMusic::Style::Guides::FreeSpeciesHarmony.with(bars: 10)
      expect(configured.with(bars: 10).guides.first).to eq HeadMusic::Style::Guides::FreeSpeciesMelody.with(dotted_rhythms: true)
    end

    it "grades through its configured members" do
      voice = fux_fifth_species_examples.first.counterpoint_voice
      too_short = free_species.with(bars: 20..)

      expect(too_short.assess(voice).fitness).to be < free_species.assess(voice).fitness
    end

    it "raises for a species composite whose members take no configuration" do
      expect { guide.with(bars: 8) }.to raise_error(ArgumentError, /bars/)
    end

    context "with the free species with imitation guide" do
      let(:with_imitation) { HeadMusic::Style::Guide.get!("free_species_with_imitation") }
      let(:settings) { {offset: 1, kind: :real, transposition: :perfect_fifth} }
      let(:configured) { with_imitation.with(imitation: settings, bars: 8..12, dotted_rhythms: true) }

      it "routes each option to the member that takes it" do
        expect(configured.guides).to eq [
          HeadMusic::Style::Guides::FreeSpeciesMelody.with(dotted_rhythms: true),
          HeadMusic::Style::Guides::FreeSpeciesHarmony.with(imitation: settings, bars: 8..12)
        ]
      end

      it "passes the imitation settings through to the guideline" do
        imitative_opening = configured.items_by_tier[:primary].detect do |item|
          item.guideline == HeadMusic::Style::Guidelines::ImitativeOpening
        end
        expect(imitative_opening.config).to eq(offset: 1, kind: :real, transposition: [5], changes: [])
      end

      it "keeps the registered guide's display name and instruction" do
        expect([configured.display_name, configured.instruction]).to eq ["Free Species With Imitation", with_imitation.instruction]
      end

      it "keeps the imitative opening, and its harmony guide's name, when only the length is configured" do
        harmony = with_imitation.with(bars: 8..12).guides.last

        expect(harmony).to eq HeadMusic::Style::Guides::FreeSpeciesHarmony.with(imitation: {}, bars: 8..12)
        expect(harmony.display_name).to eq "Free Species With Imitation Harmony"
      end

      # Its harmony guide then holds both registered configurations and is
      # named for neither, as the plain guide's is.
      it "takes the plain guide's name when a member comes to ask for a sequence too" do
        expect(with_imitation.with(sequence: {}).display_name).to eq "Free Species"
      end

      it "displays as the equal guide configured from the plain one does" do
        from_plain = HeadMusic::Style::Guide.get!("free_species").with(imitation: settings, bars: 8..12, dotted_rhythms: true)
        expect([from_plain == configured, from_plain.display_name, from_plain.instruction]).to eq [true, configured.display_name, configured.instruction]
      end

      it "displays as every equal guide does when asked for a sequence too" do
        equals = %w[free_species free_species_with_imitation free_species_with_sequence].map do |key|
          HeadMusic::Style::Guide.get!(key).with(imitation: {offset: 1}, sequence: {})
        end
        expect([equals.uniq.length, equals.map(&:display_name).uniq]).to eq [1, ["Free Species"]]
      end

      it "has no key" do
        expect(configured.key).to be_nil
      end

      it "raises for an option no member takes, naming it" do
        expect { with_imitation.with(contour: :arch) }.to raise_error(ArgumentError, /takes no option: contour/)
      end

      it "no longer takes an imitation setting as an option of its own" do
        expect { with_imitation.with(offset: 1) }.to raise_error(ArgumentError, /takes no option: offset/)
      end

      it "raises for a setting the guideline cannot read" do
        expect { with_imitation.with(imitation: {kind: :strict}) }.to raise_error(ArgumentError, /kind:/)
      end
    end

    context "with the free species with sequence guide" do
      let(:with_sequence) { HeadMusic::Style::Guide.get!("free_species_with_sequence") }
      let(:settings) { {statements: 4, offset: 1, kind: :real, transposition: :major_second, direction: :descending} }
      let(:configured) { with_sequence.with(sequence: settings, bars: 8..12, dotted_rhythms: true) }

      it "routes each option to the member that takes it" do
        expect(configured.guides).to eq [
          HeadMusic::Style::Guides::FreeSpeciesMelody.with(dotted_rhythms: true),
          HeadMusic::Style::Guides::FreeSpeciesHarmony.with(sequence: settings, bars: 8..12)
        ]
      end

      it "passes the sequence settings through to the guideline" do
        sequential_passage = configured.items_by_tier[:primary].detect do |item|
          item.guideline == HeadMusic::Style::Guidelines::SequentialPassage
        end
        expect(sequential_passage.config).to eq(statements: 4, offset: 1, kind: :real, transposition: [2], direction: :descending)
      end

      it "keeps the registered guide's display name and instruction" do
        expect([configured.display_name, configured.instruction]).to eq ["Free Species With Sequence", with_sequence.instruction]
      end

      it "says that it asks for what the species guides avoid" do
        expect(with_sequence.instruction).to include("The species guides have you avoid sequences; this guide asks for one on purpose.")
      end

      it "has no key" do
        expect(configured.key).to be_nil
      end

      it "raises for an option no member takes, naming it" do
        expect { with_sequence.with(contour: :arch) }.to raise_error(ArgumentError, /takes no option: contour/)
      end

      it "no longer takes a sequence setting as an option of its own" do
        expect { with_sequence.with(statements: 4) }.to raise_error(ArgumentError, /takes no option: statements/)
      end

      it "raises for too few statements" do
        expect { with_sequence.with(sequence: {statements: 1}) }.to raise_error(ArgumentError, /statements:/)
      end

      it "raises for a direction the guideline cannot read" do
        expect { with_sequence.with(sequence: {direction: :sideways}) }.to raise_error(ArgumentError, /direction:/)
      end

      it "takes both Hashes at once, as free species does" do
        both = with_sequence.with(imitation: {})

        expect(both.guides.last).to eq HeadMusic::Style::Guides::FreeSpeciesHarmony.with(imitation: {}, sequence: {})
      end
    end

    context "with the eighteenth-century counterpoint guide" do
      let(:eighteenth_century) { HeadMusic::Style::Guide.get!("eighteenth_century_counterpoint") }
      let(:configured) { eighteenth_century.with(bars: 8..12) }

      it "passes the length to the harmony guide" do
        expect(configured.guides).to eq [
          HeadMusic::Style::Guides::EighteenthCenturyMelody,
          HeadMusic::Style::Guides::EighteenthCenturyHarmony.with(bars: 8..12)
        ]
      end

      it "holds the length as background" do
        expect(configured.items_by_tier[:secondary]).to include HeadMusic::Style::Guidelines::BarCount.with(8..12)
      end

      it "keeps the registered guide's display name and instruction" do
        expect([configured.display_name, configured.instruction])
          .to eq ["Eighteenth Century Counterpoint", eighteenth_century.instruction]
      end

      it "has no key" do
        expect(configured.key).to be_nil
      end

      it "raises for an option no member takes, naming it" do
        expect { eighteenth_century.with(dotted_rhythms: true) }
          .to raise_error(ArgumentError, /takes no option: dotted_rhythms/)
      end

      it "raises for a setting the harmony guide's Hash does not take, naming it" do
        expect { eighteenth_century.with(imitation: {"direction" => :ascending}) }
          .to raise_error(ArgumentError, /imitation: takes .*, and not "direction"/)
      end

      it "raises for an imitation: that is not a Hash" do
        expect { eighteenth_century.with(imitation: true) }.to raise_error(ArgumentError, /imitation: must be a Hash of settings, got true/)
      end

      it "raises for a String limit: below the statements asked for" do
        expect { eighteenth_century.with(sequence: {"statements" => 4, "limit" => 3}) }
          .to raise_error(ArgumentError, /sequence: a limit of 3 is below the 4 statements asked for/)
      end
    end
  end
end
