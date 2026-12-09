require "spec_helper"

# The exercises of Salzer and Schachter, Counterpoint in Composition, pp. 25-38,
# graded by the guide written from that chapter. Page numbers are the book's.
#
# The book's own exercises break rules its text states, so "no mark" is not
# asked of them. Every mark the guide draws on Examples 1-83 and 1-84 is
# written out below with the rule it comes from.
describe HeadMusic::Style::Guide do
  let(:guide) { described_class.get("three_part_first_species") }

  def graded(label, **options)
    described_class.get("three_part_first_species").assess_flow(salzer_schachter_three_part_example(label, **options))
  end

  def guideline_name(item_assessment)
    item_assessment.guide_item.guideline.name.split("::").last
  end

  def pitches_of(mark)
    mark.voice_events.map { |note| note.pitch.to_s }.join(" ")
  end

  # Each mark as "who: Guideline bar[pitches]", who being the voice a melody
  # mark belongs to, or the texture.
  def marks_on(label, **options)
    graded(label, **options).assessments.flat_map do |assessment|
      who = assessment.voice ? assessment.voice.role.to_s : "texture"
      assessment.guide_item_assessments.flat_map do |item|
        item.marks.map { |mark| "#{who}: #{guideline_name(item)} #{mark.start_position.bar_number}[#{pitches_of(mark)}]" }
      end
    end
  end

  def texture_marks_on(label)
    marks_on(label).select { |line| line.start_with?("texture: ") }.map { |line| line.delete_prefix("texture: ") }
  end

  describe "the marks on the book's exercises" do
    # The top voice climbs a seventh by five steps and a skip before it turns:
    # the two-part melodic craft the guide keeps, not a rule of this chapter.
    it "marks Example 1-83 for its top voice's long rise, and for nothing in the texture" do
      expect(marks_on("1-83")).to eq ["top: FrequentDirectionChanges 1[E4 G4 A4 B4 C5 A4 G4]"]
    end

    # "No more than two such chords in immediate succession is a good rule of
    # thumb" (p. 28). Bars 4 to 7 hold four.
    it "marks Example 1-84a for four incomplete chords in a row" do
      expect(marks_on("1-84a")).to eq [
        "texture: LimitConsecutiveIncompleteChords 4[D3 F4 D5 G3 E4 E5 F3 D4 F5 F4 A4]"
      ]
    end

    # The upper voices lie more than an octave apart in bars 5 to 7 (p. 30).
    # Bar 5 is entered by the top voice rising as the middle falls, which
    # Example 1-70 allows; bars 6 and 7 keep the spacing. The bass climbs a
    # sixth by step before its one turn.
    it "marks Example 1-84b for upper voices more than an octave apart, and its bass's long rise" do
      expect(marks_on("1-84b")).to eq [
        "bottom: FrequentDirectionChanges 1[G2 A2 B♭2 C3 E♭3 D3 G2]",
        "texture: KeepUpperVoicesWithinOctave 6[G3 C5]",
        "texture: KeepUpperVoicesWithinOctave 7[B♭3 D5]"
      ]
    end

    # Three incomplete chords in bars 5 to 7 (p. 28), and four tenths between
    # the middle voice and the bass in bars 3 to 6, against "the prohibition of
    # more than three consecutive intervals of the same kind between any two
    # parts" (p. 32).
    it "marks Example 1-84c for three incomplete chords and four tenths in a row" do
      expect(marks_on("1-84c")).to eq [
        "texture: LimitConsecutiveIncompleteChords 5[E3 G4 E5 D3 F4 F5 F3 D5]",
        "texture: LimitParallelImperfectConsonances 3[G3 B♭4 F3 A4 E3 G4 D3 F4]"
      ]
    end

    # Fux's exercise, with the bass Mozart gave it. The cantus and the bass
    # fall together into the fifth of bar 10 while the top voice falls too,
    # where the book asks that "the remaining outer voice must move in
    # contrary direction" (p. 32). Six of its eleven outer intervals are
    # perfect, where the imperfect should predominate (p. 31). The top voice
    # peaks on the second degree, dissonant with the final, and the bass
    # moves by step in three of its ten progressions: melodic craft the guide
    # keeps from two parts. The book faults only a peak on the leading tone
    # (p. 8) and asks for "predominantly stepwise motion" of a cantus (p. 5).
    context "with Example 1-84d" do
      let(:leaps) { ["1[D3 D3]", "3[E3 G3]", "4[G3 E3]", "6[D3 F3]", "7[F3 C4]", "9[D4 A3]", "10[A3 D3]"] }
      let(:melody_marks) { ["top: ConsonantClimax 8[E5]", *leaps.map { |leap| "bottom: MostlyConjunct #{leap}" }] }
      let(:texture_marks) do
        [
          "texture: LimitSimilarMotionToPerfection 9[D4 F4 A3 E4]",
          "texture: PreferImperfectOuterIntervals 2[D3 A4 E3 B4 D3 D5 F3 C5 D4 D5 D3 D5]"
        ]
      end

      it "marks similar motion into a fifth, its perfect outer intervals, its peak, and its leaping bass" do
        expect(marks_on("1-84d")).to eq melody_marks + texture_marks
      end
    end

    # Fux's own bass, the small notes of bars 8 and 9, keeps the leaps and
    # the perfect intervals and loses the similar motion: the top voice now
    # moves against it.
    context "with Fux's bass" do
      let(:leaps) { ["1[D3 D3]", "3[E3 G3]", "4[G3 E3]", "6[D3 F3]", "7[F3 C3]", "9[D3 A3]", "10[A3 D3]"] }
      let(:melody_marks) { ["top: ConsonantClimax 8[E5]", *leaps.map { |leap| "bottom: MostlyConjunct #{leap}" }] }
      let(:texture_mark) { "texture: PreferImperfectOuterIntervals 2[D3 A4 E3 B4 D3 D5 F3 C5 D3 D5 D3 D5]" }

      it "marks Example 1-84d for the same, less the similar motion" do
        expect(marks_on("1-84d Fux")).to eq melody_marks + [texture_mark]
      end
    end
  end

  describe "the faults the text points out" do
    it "marks the tone tripled in a middle bar of Example 1-63a (p. 29)" do
      expect(texture_marks_on("1-63a")).to include("AvoidTripledTones 2[D4 D5 D5]")
    end

    # The book prints the close of an exercise in F, so the fragment's first
    # bar, on C, is read as an opening off the tonic.
    it "marks no tripled tone in Example 1-63b, where it closes the exercise" do
      expect(texture_marks_on("1-63b")).to eq ["FrameWithTonicChords 1[C4 G4 C5]"]
    end

    # The book prints five bars that break off on a chord of E, so the
    # fragment's last bars are read as a close off the tonic.
    it "marks the four tenths between the outer voices of Example 1-72 (p. 31)" do
      expect(texture_marks_on("1-72 first")).to eq [
        "FrameWithTonicChords 4[E4 B4 G5]",
        "LeadingToneCadence 4[D4 B4 F5 E4 G5]",
        "LimitParallelImperfectConsonances 2[B3 D5 C4 E5 D4 F5 E4 G5]"
      ]
    end

    it "marks the four tenths of its second version" do
      expect(texture_marks_on("1-72 second")).to eq ["LimitParallelImperfectConsonances 5[G3 B♭4 A3 C5 G3 B♭4 F♯3 A4]"]
    end

    it "marks Example 1-73 for its perfect outer intervals, and for five incomplete chords in a row (p. 31)" do
      expect(texture_marks_on("1-73")).to eq [
        "LimitConsecutiveIncompleteChords 4[D3 F4 D5 G3 E4 E5 F3 A4 F5 A3 F5 G3 B♭4 G5]",
        "PreferImperfectOuterIntervals 1[D3 D5 F3 C5 D3 D5 F3 F5 G3 G5 D3 D5]"
      ]
    end

    # Two chords are too few for the guide to grade, so its item is asked.
    def similar_motion_marks(label)
      flow = salzer_schachter_three_part_example(label)
      item = described_class.get("three_part_first_species_harmony").guide_items
        .detect { |entry| entry.guideline == HeadMusic::Style::Guidelines::LimitSimilarMotionToPerfection }
      item.assess_flow(flow, :secondary, voices: flow.voices).marks.length
    end

    it "marks nothing in the similar motion of Example 1-74 (p. 32)" do
      expect(%w[1-74a 1-74b].map { |label| similar_motion_marks(label) }).to eq [0, 0]
    end

    it "marks the top voice's skip in the first two progressions of Example 1-75, and not the two marked better" do
      expect(%w[1-75a 1-75b 1-75c 1-75d].map { |label| similar_motion_marks(label) }).to eq [1, 1, 0, 0]
    end

    # The sixth with doubling in bar 4 and the bass's recurring A are gains
    # the text describes in the revision, not rules it states.
    it "marks Example 1-82 for its top voice's three ties alone (pp. 19 and 37)" do
      expect(marks_on("1-82")).to eq ["top: LimitTies 1[G4 A4 G4]"]
    end

    it "grades Example 1-82 below its revision, Example 1-83" do
      expect(graded("1-82").fitness).to be < graded("1-83").fitness
    end
  end

  describe "the grade" do
    let(:assessment) { graded("1-84d") }

    it "is half melody and half harmony" do
      melody, harmony = assessment.fitness_by_category.values_at(:melody, :harmony)
      expect(assessment.fitness).to be_within(1e-12).of(Math.sqrt(melody * harmony))
    end

    it "takes the melody from the two added voices and never from the cantus firmus" do
      expect(assessment.assessments.filter_map(&:voice).map { |voice| voice.role.to_s }).to eq %w[top bottom]
    end

    it "judges the texture once" do
      expect(assessment.assessments.count { |member| member.voice.nil? }).to eq 1
    end

    ["1-83", "1-84a", "1-84b", "1-84c", "1-84d"].each do |label|
      it "grades Example #{label} above the two-part first species guide's grade of it" do
        flow = salzer_schachter_three_part_example(label)
        expect(graded(label).fitness).to be > described_class.get("first_species").assess_flow(flow).fitness
      end
    end

    it "does not grade a two-part exercise" do
      flow = fux_first_species_examples.first.flow
      expect(guide.assess_flow(flow)).not_to be_assessable
    end

    {"highest" => "1-72 first", "middle" => "1-83", "lowest" => "1-84c"}.each do |place, label|
      it "grades an exercise with the cantus firmus in the #{place} voice (Example #{label})" do
        expect(graded(label)).to be_assessable
      end
    end
  end

  describe "the order of the voices" do
    def signature(assessment)
      assessment.guide_item_assessments.flat_map { |item|
        item.marks.map { |mark| [guideline_name(item), mark.voice_events.map { |note| "#{note.pitch}@#{note.position}" }.sort] }
      }.sort_by(&:to_s)
    end

    ["1-83", "1-84b", "1-84c", "1-84d"].each do |label|
      [true, false].each do |cantus_role|
        context "with Example #{label}, #{cantus_role ? "its cantus firmus named" : "no voice named the cantus firmus"}" do
          let(:assessments) do
            [0, 1, 2].permutation.map { |order| graded(label, order: order, cantus_role: cantus_role) }
          end

          it "gives one grade in all six orders" do
            expect(assessments.map { |assessment| assessment.fitness.round(12) }.uniq.length).to eq 1
          end

          it "gives one set of marks in all six orders" do
            expect(assessments.map { |assessment| signature(assessment) }.uniq.length).to eq 1
          end
        end
      end
    end
  end

  describe "what one voice is shown" do
    def shown(label, guideline)
      salzer_schachter_three_part_example(label).voices.map do |voice|
        guide.assess(voice).guide_item_assessments
          .select { |item| item.guide_item.guideline == guideline }.sum { |item| item.marks.length }
      end
    end

    it "shows a mark on the upper voices to each of them and not to the bass (Example 1-84b)" do
      expect(shown("1-84b", HeadMusic::Style::Guidelines::KeepUpperVoicesWithinOctave)).to eq [2, 2, 0]
    end

    it "shows a mark on two voices' motion to those two and not to the third (Example 1-84d)" do
      expect(shown("1-84d", HeadMusic::Style::Guidelines::LimitSimilarMotionToPerfection)).to eq [0, 1, 1]
    end

    it "shows a mark on whole chords to every voice (Example 1-84a)" do
      expect(shown("1-84a", HeadMusic::Style::Guidelines::LimitConsecutiveIncompleteChords)).to eq [1, 1, 1]
    end
  end
end
