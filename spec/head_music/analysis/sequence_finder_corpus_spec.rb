require "spec_helper"

# The smallest model, justified against the species exercises, where no line
# is written in sequence on purpose. Over their 88 voices:
#
#   three notes: 17 sequences in 14 voices, 16 of two statements and one of
#                three
#   two notes:   27 sequences in 24 voices, nine of them of three statements
#
# Two statements turn up by chance in about one voice in six, which is why
# SequentialPassage asks for three by default.
describe HeadMusic::Analysis::SequenceFinder do
  example_groups = %i[
    fux_first_species_examples clendinning_first_species_examples davis_and_lybbert_first_species_examples
    fux_second_species_examples fux_third_species_examples third_species_triple_meter_examples
    fux_fourth_species_examples fux_fifth_species_examples salzer_schachter_fifth_species_examples
    schenker_fifth_species_examples
  ]

  # Written for this suite, not taken from the literature: D5 E5 D5 from
  # bar 8, twice a step lower, the third statement cut short.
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

  it "finds that one to be cut short" do
    found = sequences_at(described_class::MINIMUM_MODEL_NOTES).detect { |sequence| sequence.statement_count == 3 }
    expect([found.model.notes.map { |note| note.pitch.to_s }, found.position.to_s, found.statements.map(&:length)]).to eq [%w[D5 E5 D5], "8:1:000", [3, 3, 2]]
  end

  it "finds two statements by chance in about one voice in six" do
    found = sequences_at(described_class::MINIMUM_MODEL_NOTES)
    expect([found.length, found.map(&:voice).uniq.length]).to eq [17, 14]
  end

  it "would find many sequences of three statements at two notes" do
    expect(sequences_at(2).count { |sequence| sequence.statement_count >= 3 }).to be > 5
  end
end
