require "spec_helper"

# Each species composite grades its own species highest. A composite that
# cannot tell its species from another has a melody guide that never asks for
# the rhythm the species teaches, which is the defect FourthSpeciesMelody had.
#
# The fixtures are parsed once and every guide grades every voice once, so the
# examples read cells of one matrix rather than each regrading the corpus.
describe HeadMusic::Style::Guide do
  fixtures_by_species = {
    "first_species" => :fux_first_species_examples,
    "second_species" => :fux_second_species_examples,
    "third_species" => :fux_third_species_examples,
    "third_species_triple_meter" => :third_species_triple_meter_examples,
    "fourth_species" => :fux_fourth_species_examples,
    "fifth_species" => :fux_fifth_species_examples
  }.freeze

  # Fux's liberties, excluded by name and never by loosening the comparison.
  # Figure 85b holds a suspension whose resolution has moved on by beat 3,
  # which only Fux sanctions; EmbellishedSuspensionTreatment marks it, and the
  # one primary mark drops the composite below the fourth-species figure.
  liberties = {
    "fifth_species" => ["Fux chapter five figure 85b"]
  }.freeze

  contexts_by_species = fixtures_by_species.transform_values do |fixture_method|
    send(fixture_method).reject { |context| context.expected_messages.any? }
  end.freeze

  fitness_by_guide = Hash.new do |memo, guide_key|
    guide = described_class.get!(guide_key)
    memo[guide_key] = contexts_by_species.transform_values do |contexts|
      contexts.to_h { |context| [context.source, guide.assess(context.counterpoint_voice).fitness] }
    end
  end

  own_and_others = lambda do |guide_key, species|
    by_species = fitness_by_guide[guide_key]
    own = by_species.fetch(species).except(*liberties.fetch(guide_key, [])).values.min
    others = by_species.except(species).values.flat_map(&:values).max
    [own, others]
  end

  # first_three_species is a union of species rather than one, and free_species,
  # free_species_with_imitation, free_species_with_sequence, and
  # eighteenth_century_counterpoint set no cantus firmus, so none of them has a
  # diagonal to sit on. three_part_first_species grades three voices as a flow,
  # and its gate turns away every fixture here; its examples spec holds it
  # above first_species on its own exercises.
  off_the_diagonal = %w[
    first_three_species free_species free_species_with_imitation free_species_with_sequence
    eighteenth_century_counterpoint three_part_first_species
  ]

  it "has a fixture for every species composite" do
    expect(fixtures_by_species.keys.sort)
      .to eq((described_class::COMPOSITE_MEMBERS.keys - off_the_diagonal).sort)
  end

  fixtures_by_species.each_key do |species|
    context "for #{species}" do
      it "grades its own species at least as high as any other on the composite" do
        own, others = own_and_others.call(species, species)
        expect(own).to be >= others
      end

      it "grades its own species at least as high as any other on the melody guide" do
        own, others = own_and_others.call("#{species}_melody", species)
        expect(own).to be >= others
      end
    end
  end

  it "discounts a first-species line on the fourth-species composite" do
    expect(fitness_by_guide["fourth_species"].fetch("first_species").values.max).to be <= 0.85
  end

  (fixtures_by_species.keys - ["fifth_species"]).each do |species|
    it "discounts a #{species} line on the fifth-species composite" do
      expect(fitness_by_guide["fifth_species"].fetch(species).values.max).to be <= 0.85
    end
  end

  liberties.each do |guide_key, sources|
    sources.each do |source|
      it "finds #{source} among the fixtures and marks it on #{guide_key}" do
        expect(fitness_by_guide[guide_key].fetch(guide_key).fetch(source)).to be < 1
      end
    end
  end
end
