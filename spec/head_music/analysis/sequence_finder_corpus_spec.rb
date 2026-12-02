require "spec_helper"

# The smallest model, justified against the species exercises, where no line
# is written in sequence on purpose. Over their 88 voices:
#
#   three notes: 15 sequences in 12 voices, 14 of two statements and one of
#                three
#   two notes:   26 sequences in 22 voices, seven of them of three statements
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

  # Written for this suite, not taken from the literature: E5 D5 E5 from
  # the last beat of bar 7, twice a step lower.
  chance_sequences = ["Constructed triple-meter third species on Fux's D dorian cantus firmus"]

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

  it "finds no sequence of four statements" do
    expect(exercises_with(4)).to be_empty
  end

  it "finds a sequence of three statements only where excluded by name" do
    expect(exercises_with(3).map(&:source)).to eq chance_sequences
  end

  it "finds that one's three statements whole" do
    found = sequences_at(described_class::MINIMUM_MODEL_NOTES).detect { |sequence| sequence.statement_count == 3 }
    expect([found.model.notes.map { |note| note.pitch.to_s }, found.position.to_s, found.statements.map(&:length)]).to eq [%w[E5 D5 E5], "7:3:000", [3, 3, 3]]
  end

  it "finds two statements by chance in about one voice in seven" do
    found = sequences_at(described_class::MINIMUM_MODEL_NOTES)
    expect([found.length, found.map(&:voice).uniq.length]).to eq [15, 12]
  end

  # Its counterpoint opens D4 E4 F4 G4 A4 B4 C5 D5, which a reading cut
  # from a longer stretch would call four notes restated a fifth higher.
  it "reads no sequence in the scale that opens Fux's figure 55" do
    exercise = exercises.detect { |candidate| candidate.source == "Fux chapter three figure 55" }
    expect(described_class.new(exercise.flow).sequences.map { |sequence| sequence.position.to_s }).not_to include "1:1:000"
  end

  it "would find many sequences of three statements at two notes" do
    found = sequences_at(2)
    expect([found.length, found.map(&:voice).uniq.length, found.count { |sequence| sequence.statement_count >= 3 }]).to eq [26, 22, 7]
  end
end
