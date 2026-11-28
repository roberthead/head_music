require "spec_helper"

# A student who writes the way the textbooks do is not marked down for it: the
# published fifth-species exercises grade highly under the fifth species
# guides. Highly, not perfectly. Every mark left on one is a recorded verdict,
# the author's liberty against a rule the guides hold, so a new mark fails here
# by name and so does one that disappears.
#
# The fixtures are parsed once and each guide grades each line once.
describe HeadMusic::Style::Guide do
  fixtures = %i[
    fux_fifth_species_examples salzer_schachter_fifth_species_examples schenker_fifth_species_examples
  ].freeze

  examples = fixtures.flat_map { |fixture| send(fixture) }.reject { |example| example.expected_messages.any? }.freeze

  # The lowest grade the lines reach under each guide, rounded down to two
  # places.
  floors = {"fifth_species_melody" => 0.95, "fifth_species_harmony" => 0.97}.freeze

  # Below the floor with its marks settled. Excluded by name, never by
  # loosening the comparison.
  exclusions = {
    "fifth_species_harmony" => {
      "Fux chapter five figure 85b" => "a suspension whose resolution has moved on by beat 3, which only Fux sanctions"
    }
  }.freeze

  # Source, guideline, the liberty, and where the mark falls.
  recorded_marks = [
    ["Fux chapter five figure 82", "StepOutOfUnison", "interior unisons left by leap",
      ["3:3:000 to 4:1:000", "4:2:000 to 5:2:000"]],
    ["Fux chapter five figure 82", "AvoidCrossingVoices", "bar 2 dips under the cantus firmus",
      ["2:1:000 to 3:1:000", "2:1:000 to 3:1:000"]],
    ["Fux chapter five figure 84a", "ConsonantClimax", "the phrygian line opens and closes on its peak",
      ["1:3:000 to 2:2:000", "8:3:000 to 9:3:000", "10:1:000 to 11:1:000"]],
    ["Fux chapter five figure 84a", "StepOutOfUnison", "an interior unison left by leap",
      ["8:2:000 to 9:3:000"]],
    ["Fux chapter five figure 84a", "AvoidCrossingVoices", "bar 6 dips under the cantus firmus's peak",
      ["6:1:000 to 7:1:000"]],
    ["Fux chapter five figure 85a", "StepOutOfUnison", "an interior unison left by leap",
      ["3:2:000 to 4:2:000"]],
    ["Fux chapter five figure 85b", "AlwaysMove", "a half note repeated across the bar line",
      ["9:3:000 to 10:2:000"]],
    ["Fux chapter five figure 85b", "EmbellishedSuspensionTreatment", exclusions.dig("fifth_species_harmony", "Fux chapter five figure 85b"),
      ["1:3:000 to 2:2:000"]],
    ["Fux chapter five figure 86a", "StepOutOfUnison", "an interior unison left by leap",
      ["8:2:000 to 9:2:000"]],
    ["Fux chapter five figure 87 upper counterpoint (scan only; no kern transcription)", "ConsonantClimax",
      "the peak re-approached by leap within one bar", ["7:1:000 to 7:2:000", "7:3:000 to 8:2:000"]],
    ["Fux chapter five figure 88a", "PreferLongBeforeShort", "Fux's own N.B.",
      ["5:1:000 to 6:1:000"]],
    ["Salzer and Schachter Example 5-21a", "ConsonantClimax", "the peak returns as the upper neighbor of the next suspension",
      ["3:3:000 to 4:2:000", "5:2:000 to 5:2:480"]],
    ["Salzer and Schachter Example 5-21b", "AvoidOverlappingVoices", "both voices rise out of a unison",
      ["4:1:000 to 4:2:000"]],
    ["Salzer and Schachter Example 5-21c", "ConsonantClimax", "the peak is the seventh step, held as a suspension",
      ["5:3:000 to 6:3:000"]],
    ["Salzer and Schachter Example 5-21c", "LimitOctaveLeaps", "two octave leaps",
      ["5:1:000 to 6:3:000", "7:1:000 to 7:3:000"]],
    ["Salzer and Schachter Example 5-21c", "PrepareOctaveLeaps", "an octave leap that continues a step down",
      ["6:3:000 to 7:3:000"]],
    ["Salzer and Schachter Example 5-21e", "ConsonantClimax", "the phrygian line closes on its peak",
      ["3:3:000 to 4:2:000", "9:1:000 to 10:1:000"]],
    ["Salzer and Schachter Example 5-21e", "PrepareOctaveLeaps", "an octave leap that continues a step up",
      ["2:4:000 to 4:2:000"]],
    ["Salzer and Schachter Example 5-21f", "LimitOctaveLeaps", "three octave leaps",
      ["2:1:000 to 3:3:000", "5:1:000 to 5:4:000", "7:1:000 to 7:3:000"]],
    ["Salzer and Schachter Example 5-21f", "SingableRange", "an eleventh, from B2 to E4",
      ["2:1:000 to 2:3:000", "5:3:000 to 5:4:000", "7:2:000 to 7:3:000"]],
    ["Salzer and Schachter Example 5-21f", "PrepareOctaveLeaps", "two octave leaps that continue a step",
      ["4:3:000 to 5:4:000", "6:4:000 to 7:3:000"]],
    ["Salzer and Schachter Example 5-21g (Mozart, from the Attwood studies)", "StepOutOfUnison",
      "Mozart leaves two unisons by leap", ["2:3:000 to 3:1:000", "3:3:000 to 4:1:000"]],
    ["Salzer and Schachter Example 5-21g (Mozart, from the Attwood studies)", "AvoidCrossingVoices",
      "bar 7 dips under the cantus firmus's peak", ["7:1:000 to 8:1:000"]],
    ["Salzer and Schachter Example 5-21h (Mozart, from the Attwood studies)", "SingableIntervals",
      "Mozart leaps up a major sixth", ["5:2:000 to 6:2:000"]],
    ["Schenker Kontrapunkt I Example 514 no. 10, upper counterpoint", "AvoidCrossingVoices",
      "bar 7 dips under the cantus firmus's peak", ["7:1:000 to 8:1:000"]],
    ["Schenker Kontrapunkt I Example 514 no. 10, upper counterpoint", "NoParallelPerfectAcrossBarline",
      "a fifth leapt into on beat 2 of bar 5, two quarters before the next", ["5:1:000 to 7:1:000"]],
    ["Schenker Kontrapunkt I Example 514 no. 10, lower counterpoint", "Diatonic",
      "B flat as the upper neighbor of A, and rising to C", ["4:3:000 to 5:3:000", "6:4:000 to 7:1:000"]],
    ["Schenker Kontrapunkt I Example 514 no. 10, lower counterpoint", "SingableIntervals",
      "a minor sixth down", ["3:2:000 to 3:4:000"]]
  ].freeze

  assessments = Hash.new do |memo, guide_key|
    guide = described_class.get!(guide_key)
    memo[guide_key] = examples.to_h { |example| [example.source, guide.assess(example.counterpoint_voice)] }
  end

  marks_on = lambda do |source|
    floors.keys.flat_map { |guide_key| assessments[guide_key].fetch(source).guide_item_assessments }
      .reject(&:adherent?)
      .to_h { |item| [item.guideline.name.split("::").last, item.marks.map(&:code)] }
  end

  it "holds twelve lines by Fux, eight from Salzer and Schachter, and two by Schenker" do
    expect(fixtures.map { |fixture| send(fixture).length }).to eq [12, 8, 2]
  end

  floors.each do |guide_key, floor|
    describe guide_key do
      excluded = exclusions.fetch(guide_key, {})
      graded = examples.map(&:source) - excluded.keys

      it "asks for at least 0.95" do
        expect(floor).to be >= 0.95
      end

      graded.each do |source|
        it "grades #{source} at #{floor} or above" do
          expect(assessments[guide_key].fetch(source).fitness).to be >= floor
        end
      end

      it "takes its floor from the lowest grade among them" do
        expect(graded.map { |source| assessments[guide_key].fetch(source).fitness }.min.floor(2)).to eq floor
      end

      excluded.each do |source, liberty|
        it "finds #{source} among the fixtures, below 0.95 for #{liberty}" do
          expect(assessments[guide_key].fetch(source).fitness).to be < 0.95
        end
      end
    end
  end

  examples.each do |example|
    recorded = recorded_marks.select { |source, *| source == example.source }

    it "leaves #{recorded.empty? ? "no mark" : "only its recorded marks"} on #{example.source}" do
      expect(marks_on.call(example.source)).to eq(recorded.to_h { |_, guideline, _, codes| [guideline, codes] })
    end
  end

  it "records marks only against fixtures it holds" do
    expect(recorded_marks.map(&:first).uniq - examples.map(&:source)).to be_empty
  end
end
