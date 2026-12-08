require "spec_helper"

# The smallest model, justified against the species exercises, where no line
# is written in sequence on purpose. Over their 88 voices:
#
#   three notes: 13 sequences in 12 voices, each of two statements
#   two notes:   24 sequences in 22 voices, six of them of three statements
#
# Two statements turn up by chance in about one voice in seven, which is why
# SequentialPassage asks for three by default.
describe HeadMusic::Analysis::SequenceFinder do
  example_groups = %i[
    fux_first_species_examples clendinning_first_species_examples davis_and_lybbert_first_species_examples
    fux_second_species_examples fux_third_species_examples third_species_triple_meter_examples
    fux_fourth_species_examples fux_fifth_species_examples salzer_schachter_fifth_species_examples
    schenker_fifth_species_examples
  ]

  let(:exercises) { example_groups.flat_map { |group| send(group) } }
  let(:voices) { exercises.flat_map { |exercise| exercise.flow.voices.select { |voice| voice.notes.length >= 3 } } }

  def sequences_at(minimum_model_notes)
    exercises.flat_map { |exercise| described_class.new(exercise.flow, minimum_model_notes: minimum_model_notes).sequences }
  end

  def exercises_with(statements)
    exercises.select { |exercise| described_class.new(exercise.flow).sequences.any? { |sequence| sequence.statement_count >= statements } }
  end

  it "measures every voice of the species exercises in the suite" do
    expect([exercises.length, voices.length]).to eq [44, 88]
  end

  it "finds no sequence of three statements" do
    expect(exercises_with(3)).to be_empty
  end

  it "finds two statements by chance in about one voice in seven" do
    found = sequences_at(described_class::MINIMUM_MODEL_NOTES)
    expect([found.length, found.map(&:voice).uniq.length]).to eq [13, 12]
  end

  # Its counterpoint opens D4 E4 F4 G4 A4 B4 C5 D5, which a reading cut
  # from a longer stretch would call four notes restated a fifth higher.
  it "reads no sequence in the scale that opens Fux's figure 55" do
    exercise = exercises.detect { |candidate| candidate.source == "Fux chapter three figure 55" }
    expect(described_class.new(exercise.flow).sequences.map { |sequence| sequence.position.to_s }).not_to include "1:1:000"
  end

  it "would find many sequences of three statements at two notes" do
    found = sequences_at(2)
    expect([found.length, found.map(&:voice).uniq.length, found.count { |sequence| sequence.statement_count >= 3 }]).to eq [24, 22, 6]
  end
end
