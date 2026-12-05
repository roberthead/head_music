class HeadMusic::Analysis::HarmonyReader
  # Every constant the reader is tuned by.
  TUNING = {
    # What a beat's notes weigh.
    weight_begun_inside_the_beat: 0.4,
    weight_stepped_through_on_the_beat: 0.6,
    weight_stepped_through_inside_the_beat: 0.4,
    weight_stepped_on_one_side: 0.75,

    # What a chord scores against them.
    non_chord_tone_cost: 0.4,
    absent_root_cost: 0.2,
    absent_third_cost: 0.2,
    absent_fifth_cost: 0.1,
    absent_seventh_cost: 10.0,
    least_weight_of_a_seventh: 0.05,
    chromatic_member_cost: 0.08,
    seventh_chord_cost: 0.05,
    rank_costs: [0.0, 0.08, 0.2, 0.2].freeze,
    bass_on_root_bonus: 0.4,
    bass_on_third_bonus: 0.05,
    bass_weight_scale: 1.5,

    # What the path pays to change root, by the strength of the beat it changes on.
    root_change_cost: 0.3,
    root_change_scale: {100 => 0.25, 80 => 0.6, 60 => 1.0}.freeze,

    # The lead below which a chord's rival is too close to call.
    ambiguity_margin: 0.2
  }.freeze
end
