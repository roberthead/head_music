require "spec_helper"

# The default minimum, justified against the cantus firmus exercises of the
# species literature, where no voice imitates another on purpose. Counting the
# exercises that show an imitation by chance, and those that show an unchanged
# one, at each minimum:
#
#   four notes: 8 exercises, 6 with an unchanged imitation
#   five notes: 2 exercises, none unchanged, both with an inversion that
#               matches in full
#   six notes:  1 exercise, a loose inverted diminution
#
# Six is the shortest length at which chance stops producing an imitation
# that matches in full.
describe HeadMusic::Analysis::ImitationFinder do
  example_groups = %i[
    fux_first_species_examples clendinning_first_species_examples davis_and_lybbert_first_species_examples
    fux_second_species_examples fux_third_species_examples third_species_triple_meter_examples
    fux_fourth_species_examples fux_fifth_species_examples salzer_schachter_fifth_species_examples
    schenker_fifth_species_examples
  ]

  # A second species line that happens to hold its cantus firmus upside down
  # in half the note values for nine notes, three intervals in four.
  chance_imitations = ["Fux chapter two figure 33"]

  let(:exercises) { example_groups.flat_map { |group| send(group) } }

  def exercises_with_imitation(minimum_notes)
    exercises.select { |exercise| described_class.new(exercise.flow, minimum_notes: minimum_notes).imitations.any? }
  end

  it "measures every cantus firmus exercise in the suite" do
    expect(exercises.length).to eq 44
  end

  it "finds no unchanged imitation at the default minimum" do
    found = exercises.flat_map { |exercise| described_class.new(exercise.flow).candidates }
    expect(found.select(&:unchanged?)).to be_empty
  end

  it "finds imitation of any kind at the default minimum only where excluded by name" do
    expect(exercises_with_imitation(described_class::MINIMUM_NOTES).map(&:source)).to eq chance_imitations
  end

  it "finds that one to be a loose inverted diminution" do
    exercise = exercises.detect { |candidate| candidate.source == chance_imitations.first }
    imitation = described_class.new(exercise.flow).imitations.first
    expect([imitation.changes, imitation.length, imitation.interval_match]).to eq [%i[inversion diminution], 9, 0.75]
  end

  it "finds no imitation that matches in full at the default minimum" do
    found = exercises.flat_map { |exercise| described_class.new(exercise.flow).candidates }
    expect(found.select { |imitation| imitation.match == 1 }).to be_empty
  end

  it "would find imitation that matches in full by chance at five notes" do
    found = exercises.flat_map { |exercise| described_class.new(exercise.flow, minimum_notes: 5).candidates }
    expect(found.select { |imitation| imitation.match == 1 }.map(&:changes)).to eq [[:inversion], %i[inversion diminution]]
  end

  it "would find unchanged imitation by chance at four notes" do
    found = exercises.flat_map { |exercise| described_class.new(exercise.flow, minimum_notes: 4).candidates }
    expect(found.select(&:unchanged?)).not_to be_empty
  end

  it "would find imitation by chance in many exercises at four notes" do
    expect(exercises_with_imitation(4).length).to be > 5
  end
end
