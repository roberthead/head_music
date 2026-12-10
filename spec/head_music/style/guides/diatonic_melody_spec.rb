require "spec_helper"

describe HeadMusic::Style::Guides::DiatonicMelody do
  let(:guide_items) { described_class.guide_items }
  let(:guideline_classes) { guidelines_of(described_class) }

  describe "guide items" do
    let(:included_guideline_classes) do
      [
        HeadMusic::Style::Guidelines::ConsonantClimax,
        HeadMusic::Style::Guidelines::Diatonic,
        HeadMusic::Style::Guidelines::LimitOctaveLeaps,
        HeadMusic::Style::Guidelines::ModerateDirectionChanges,
        HeadMusic::Style::Guidelines::MostlyConjunct,
        HeadMusic::Style::Guidelines::PrepareOctaveLeaps,
        HeadMusic::Style::Guidelines::SingableRange
      ]
    end

    let(:included_configured_items) do
      [
        configured(HeadMusic::Style::Guidelines::LargeLeaps, minimum: :perfect_fourth, recovery: %i[consonant_triad any_step repetition opposite_leap_within]),
        configured(HeadMusic::Style::Guidelines::SingableIntervals, ascending: described_class::SINGABLE_INTERVALS, descending: described_class::SINGABLE_INTERVALS)
      ]
    end

    let(:omitted_guidelines) do
      [
        HeadMusic::Style::Guidelines::StartOnTonic,
        HeadMusic::Style::Guidelines::EndOnTonic,
        HeadMusic::Style::Guidelines::NoRests,
        HeadMusic::Style::Guidelines::NotesSameLength,
        HeadMusic::Style::Guidelines::StepToFinalNote
      ]
    end

    it "includes the free diatonic melody guidelines" do
      expect(guideline_classes).to include(*included_guideline_classes)
      expect(guide_items).to include(*included_configured_items)
    end

    it "omits the cantus-firmus-specific guidelines" do
      expect(guideline_classes).not_to include(*omitted_guidelines)
    end

    it "permits major sixths in the singable intervals" do
      expect(described_class::SINGABLE_INTERVALS).to include("M6")
    end

    it "replaces the unconfigured core SingableIntervals with the configured version" do
      expect(guide_items).not_to include(configured(HeadMusic::Style::Guidelines::SingableIntervals))
      expect(guide_items).to include(
        configured(HeadMusic::Style::Guidelines::SingableIntervals, ascending: described_class::SINGABLE_INTERVALS, descending: described_class::SINGABLE_INTERVALS)
      )
    end

    describe "loosened note-count range of 5 to 32" do
      # Scoped to the primaries: MinimumNotes appears twice now, once as the
      # gate asking whether this is a melody at all and once as the prescription
      # for how long a free diatonic melody should run.
      def configured_for(guideline_class)
        described_class.primary_items.find { |item| item.guideline == guideline_class }
      end

      it "sets a minimum of 5 notes" do
        expect(configured_for(HeadMusic::Style::Guidelines::MinimumNotes).config).to eq(minimum: 5)
      end

      it "asks the assessability question separately, at three notes" do
        expect(described_class.gate_items).to include(
          configured(HeadMusic::Style::Guidelines::MinimumNotes, minimum: 3)
        )
      end

      it "sets a maximum of 32 notes" do
        expect(configured_for(HeadMusic::Style::Guidelines::MaximumNotes).config).to eq(maximum: 32)
      end
    end
  end

  describe ".with" do
    let(:guidelines) { HeadMusic::Style::Guidelines }
    let(:end_on_tonic) { guidelines::EndOnTonic }
    let(:eight_notes) { guidelines::MinimumNotes.with(8) }
    let(:lesson) { described_class.with(teaching: [end_on_tonic, eight_notes]) }
    let(:tiers) { lesson.items_by_tier }

    it "returns a configured guide" do
      expect(lesson).to configured_guide(described_class, teaching: [HeadMusic::Style::GuideItem.wrap(end_on_tonic), eight_notes])
    end

    it "teaches the named guidelines, in the order given" do
      expect(tiers[:primary]).to eq [HeadMusic::Style::GuideItem.wrap(end_on_tonic), eight_notes]
    end

    it "keeps the gates of the unconfigured guide" do
      expect(tiers[:gate]).to eq described_class.gate_items
    end

    it "moves what the unconfigured guide teaches to the background, less what the lesson teaches" do
      expect(tiers[:secondary]).to eq(described_class.primary_items.reject { |item| item.guideline == guidelines::MinimumNotes })
    end

    it "does not grade a taught guideline again at the background's setting" do
      expect(tiers[:secondary].map(&:guideline)).not_to include(guidelines::MinimumNotes)
    end

    it "keeps the whole background when the lesson teaches nothing the guide does" do
      expect(described_class.with(teaching: [end_on_tonic]).items_by_tier[:secondary]).to eq described_class.primary_items
    end

    it "leaves the unconfigured guide's own tiers as they were" do
      expect { lesson }.not_to change { [described_class.gate_items, described_class.primary_items, described_class.secondary_items] }
    end

    it "leaves the unconfigured guide holding the very lists it held" do
      held = described_class.primary_items

      expect { lesson }.not_to change { described_class.primary_items.equal?(held) }.from(true)
    end

    it "answers the melody category" do
      expect(lesson.category).to eq :melody
    end

    it "is known by the name of the guide it configures" do
      expect(lesson.display_name).to eq "Diatonic Melody"
    end

    it "borrows the instruction of the guide it configures" do
      expect(lesson.instruction).to eq described_class.instruction
    end

    it "holds no registry key" do
      expect(lesson.key).to be_nil
    end

    describe "with a contour" do
      let(:contoured_lesson) { described_class.with(teaching: [end_on_tonic], contour: :arch) }

      it "teaches the contour after the named guidelines" do
        expect(contoured_lesson.items_by_tier[:primary].last).to eq guidelines::Contoured.with(:arch)
      end

      it "gates on the motion the contour needs" do
        expect(contoured_lesson.items_by_tier[:gate]).to eq [*described_class.gate_items, guidelines::MinimumMelodicIntervals.with(2)]
      end

      it "adds no motion gate for a static contour" do
        expect(described_class.with(contour: :static).items_by_tier[:gate]).to eq described_class.gate_items
      end

      HeadMusic::Style::Guidelines::Contoured::CONTOURS.each do |contour|
        it "holds what #{contour}_contour_melody holds when the #{contour} contour is all it teaches" do
          registered = HeadMusic::Style::Guide.get("#{contour}_contour_melody")
          expect(described_class.with(contour: contour).items_by_tier).to eq registered.items_by_tier
        end
      end
    end

    describe "equal configurations" do
      it "are equal whether a guideline arrives as a class or as an item" do
        expect(described_class.with(teaching: [end_on_tonic]))
          .to eq described_class.with(teaching: [HeadMusic::Style::GuideItem.wrap(end_on_tonic)])
      end

      it "are equal whether a lone guideline arrives in a list or by itself" do
        expect(described_class.with(teaching: end_on_tonic)).to eq described_class.with(teaching: [end_on_tonic])
      end

      it "are equal however the contour is spelled" do
        expect(described_class.with(contour: "Arch")).to eq described_class.with(contour: :arch)
      end

      it "are equal whether nothing is taught by omission or by an empty list" do
        expect(described_class.with(teaching: [], contour: nil)).to eq described_class.with
      end

      it "store nothing when nothing is asked for, as the guide did before it took options" do
        expect([described_class.with, described_class.with(teaching: []), described_class.with(contour: nil)].map(&:options)).to all(eq({}))
      end

      it "differ when the order of the lesson differs" do
        expect(described_class.with(teaching: [eight_notes, end_on_tonic])).not_to eq lesson
      end

      # An item equals itself at another strength, and the two lessons grade
      # one melody differently.
      it "differ when a guideline is taught at another strength" do
        expect(described_class.with(teaching: [end_on_tonic.with(strength: :weak), eight_notes])).not_to eq lesson
      end

      it "are distinct hash keys when a guideline is taught at another strength" do
        weaker = described_class.with(teaching: [end_on_tonic.with(strength: :weak), eight_notes])
        expect({lesson => :found}[weaker]).to be_nil
      end
    end

    describe "with nothing to teach" do
      it "holds the tiers of the unconfigured guide" do
        expect(described_class.with(teaching: []).items_by_tier).to eq described_class.items_by_tier
      end
    end

    describe "layering" do
      it "replaces the lesson and keeps the contour" do
        layered = described_class.with(teaching: [end_on_tonic], contour: :arch).with(teaching: [eight_notes])
        expect(layered).to eq described_class.with(teaching: [eight_notes], contour: :arch)
      end
    end

    # No assess call in these: a configuration checked only at grading would
    # let each of them pass.
    describe "rejections" do
      it "names the guide and the option it does not take" do
        expect { described_class.with(guidelines: [end_on_tonic]) }.to raise_error(
          ArgumentError, /DiatonicMelody does not take :guidelines\. It takes: :teaching, :contour/
        )
      end

      it "shows a string key as written, so it is not mistaken for the option" do
        expect { described_class.with("teaching" => [end_on_tonic]) }.to raise_error(
          ArgumentError, /does not take "teaching"\. It takes: :teaching, :contour/
        )
      end

      it "refuses a contour outside the closed set" do
        expect { described_class.with(contour: :spiral) }.to raise_error(ArgumentError, /Contour must be one of/)
      end

      [false, ""].each do |contour|
        it "refuses #{contour.inspect} as a contour, since only nil means none" do
          expect { described_class.with(contour: contour) }.to raise_error(ArgumentError, /Contour must be one of/)
        end
      end

      ["end_on_tonic", :end_on_tonic, String, 8].each do |entry|
        it "refuses #{entry.inspect} as something to teach, naming it" do
          expect { described_class.with(teaching: [entry]) }.to raise_error(
            ArgumentError, /DiatonicMelody teaches guidelines, not #{Regexp.escape(entry.inspect)}/
          )
        end
      end

      it "refuses a guideline taught twice" do
        expect { described_class.with(teaching: [end_on_tonic, end_on_tonic]) }.to raise_error(
          ArgumentError, /same guideline and configuration more than once: .*EndOnTonic/
        )
      end

      it "refuses a taught guideline that repeats a gate at the gate's setting" do
        expect { described_class.with(teaching: [guidelines::MinimumNotes.with(3)]) }.to raise_error(
          ArgumentError, /same guideline and configuration more than once: .*MinimumNotes/
        )
      end

      it "refuses a guideline taught at two settings" do
        expect { described_class.with(teaching: [eight_notes, guidelines::MinimumNotes.with(10)]) }.to raise_error(
          ArgumentError, /one guideline at more than one setting/
        )
      end

      it "refuses a contour that is also named among the guidelines" do
        expect { described_class.with(teaching: [guidelines::Contoured.with(:valley)], contour: :arch) }.to raise_error(
          ArgumentError, /one guideline at more than one setting/
        )
      end
    end

    describe ".as_background" do
      it "takes a lone guideline for a list of one" do
        expect(described_class.as_background(primary: end_on_tonic)).to eq described_class.as_background(primary: [end_on_tonic])
      end

      it "refuses an entry that is not a guideline" do
        expect { described_class.as_background(primary: ["end_on_tonic"]) }.to raise_error(ArgumentError, /holds a guideline, not "end_on_tonic"/)
      end

      it "holds the unconfigured tiers when asked for them with no lesson" do
        expect(described_class.items_by_tier(teaching: nil)).to eq described_class.items_by_tier
      end
    end

    describe "grading" do
      let(:tonic_lesson) { described_class.with(teaching: [end_on_tonic, guidelines::StepToFinalNote, eight_notes]) }
      let(:ending_on_the_leading_tone) { melody("E|F|G|A|G|F|E|D|C|D|C|B,|]") }
      let(:ending_on_the_tonic) { melody("E|F|G|A|G|F|E|D|E|D|C|]") }
      let(:tonic_assessment) do
        tonic_lesson.assess(ending_on_the_leading_tone).guide_item_assessments.detect { |item| item.guideline == end_on_tonic }
      end

      def melody(bars)
        HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\n#{bars}").voices.first
      end

      it "finds no fault in a melody ending on the leading tone when unconfigured" do
        expect(described_class.assess(ending_on_the_leading_tone).fitness).to eq 1.0
      end

      it "grades the taught guideline in the primary tier" do
        expect(tonic_assessment.tier).to eq :primary
      end

      it "marks the same melody for not ending on the tonic once that is taught" do
        expect(tonic_assessment.fitness).to be < 1.0
      end

      it "lowers that melody's grade" do
        expect(tonic_lesson.assess(ending_on_the_leading_tone).fitness).to be < 1.0
      end

      it "finds no fault once the melody ends on the tonic" do
        expect(tonic_lesson.assess(ending_on_the_tonic).fitness).to eq 1.0
      end
    end
  end

  describe "analysis of familiar melodies" do
    subject(:analysis) { HeadMusic::Style::GuideAssessment.new(described_class, voice) }

    let(:flow) { HeadMusic::Notation::ABC.parse(abc) }
    let(:voice) { flow.voices.first }

    # ConsonantClimax reports two different violations; these voices repeat
    # their peak rather than peaking on a dissonance.
    let(:repeated_climax_message) { "Peak once, or twice with a step between." }
    let(:maximum_notes_message) { "Write up to thirty-two notes." }

    context "with Three Blind Mice" do
      let(:three_blind_mice_phrase) { "E2D C3|" }
      let(:see_how_they_run_phrase) { "G2F F2E|" }
      let(:they_all_ran_phrase) { "GccBAB|c2G G3|" }

      let(:opening_phrases_abc) do
        <<~ABC
          X:1
          T:Three Blind Mice (opening phrases)
          M:6/8
          L:1/8
          K:C
          #{three_blind_mice_phrase * 2}#{see_how_they_run_phrase * 2}
        ABC
      end

      context "with the opening phrases" do
        let(:abc) { opening_phrases_abc }

        it { is_expected.not_to be_adherent }

        it "objects only to the climax note recurring in each 'see how they run' phrase" do
          expect(analysis.messages).to eq([repeated_climax_message])
        end

        it "scores well despite the repeated climax" do
          expect(analysis.fitness).to be_between(0.9, 1.0).exclusive
        end
      end

      context "with the full round" do
        let(:abc) do
          <<~ABC
            X:1
            T:Three Blind Mice
            M:6/8
            L:1/8
            K:C
            #{three_blind_mice_phrase * 2}#{see_how_they_run_phrase * 2}
            #{they_all_ran_phrase * 2}#{three_blind_mice_phrase}
          ABC
        end

        it { is_expected.not_to be_adherent }

        it "objects to the repeated climax and the length" do
          expect(analysis.messages).to contain_exactly(repeated_climax_message, maximum_notes_message)
        end

        it "scores lower at thirty-five notes than the opening phrases alone" do
          opening_voice = HeadMusic::Notation::ABC.parse(opening_phrases_abc).voices.first
          opening_analysis = HeadMusic::Style::GuideAssessment.new(described_class, opening_voice)
          expect(analysis.fitness).to be < opening_analysis.fitness
          expect(analysis.fitness).to be_between(0.85, 0.92)
        end
      end
    end

    context "with Twinkle, Twinkle, Little Star" do
      # "Twin-kle twin-kle lit-tle star": quarters with a half at each phrase end
      let(:first_couplet) { "CCGG|AAG2|FFEE|DDC2|" }
      let(:up_above_the_world_couplet) { "GGFF|EED2|" * 2 }

      let(:first_couplet_abc) do
        <<~ABC
          X:1
          T:Twinkle, Twinkle, Little Star (first couplet)
          M:4/4
          L:1/4
          K:C
          #{first_couplet}
        ABC
      end

      context "with the first couplet" do
        let(:abc) { first_couplet_abc }

        it { is_expected.not_to be_adherent }

        it "objects only to the immediately repeated climax on 'little'" do
          expect(analysis.messages).to eq([repeated_climax_message])
        end

        it "scores well despite the repeated climax" do
          expect(analysis.fitness).to be_between(0.9, 1.0).exclusive
        end
      end

      context "with the whole song" do
        let(:abc) do
          <<~ABC
            X:1
            T:Twinkle, Twinkle, Little Star
            M:4/4
            L:1/4
            K:C
            #{first_couplet}#{up_above_the_world_couplet}#{first_couplet}
          ABC
        end

        it { is_expected.not_to be_adherent }

        it "objects to the repeated climax and the length" do
          expect(analysis.messages).to contain_exactly(repeated_climax_message, maximum_notes_message)
        end

        it "scores lower at forty-two notes than the first couplet alone" do
          couplet_voice = HeadMusic::Notation::ABC.parse(first_couplet_abc).voices.first
          couplet_analysis = HeadMusic::Style::GuideAssessment.new(described_class, couplet_voice)
          expect(analysis.fitness).to be < couplet_analysis.fitness
          expect(analysis.fitness).to be_between(0.85, 0.92)
        end
      end
    end

    context "with one verse of Over the Rainbow" do
      # the eight-bar A section in C major
      let(:abc) do
        <<~ABC
          X:1
          T:Over the Rainbow
          M:4/4
          L:1/8
          K:C
          C4c4|      % Some-where
          B2GAB2c2|  % o-ver the rain-bow
          C4A4|      % way up
          G8|        % high
          A,4F4|     % There's a
          E2CDE2F2|  % land that I heard of
          D2B,CD2E2| % once in a lul-la
          C8|        % by
        ABC
      end

      let(:octave_leaps_message) { "Use a maximum of one octave leap." }
      let(:singable_intervals_message) { "Use only P1, m2, M2, m3, M3, P4, P5, m6, M6, P8 in the melodic line." }

      it { is_expected.not_to be_adherent }

      it "objects to the second octave leap and the minor seventh drop, but not the major sixth" do
        expect(analysis.messages).to contain_exactly(octave_leaps_message, singable_intervals_message)
      end

      it "accepts the climax because the opening octave reads as a descending melody with a single low point" do
        expect(analysis.messages).not_to include(repeated_climax_message)
      end

      it "scores in the acceptable range despite the wide leaps" do
        expect(analysis.fitness).to be_between(0.85, 0.95).exclusive
      end
    end
  end
end
