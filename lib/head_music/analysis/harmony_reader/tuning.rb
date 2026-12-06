class HeadMusic::Analysis::HarmonyReader
  # Every constant the reader is tuned by. The values were set in e6c2a585 on
  # Kennan's printed analyses (harmony_reader_kennan_spec), the DCML
  # annotations of Bach's suites (harmony_reader_dcml_spec), and the fifteen
  # inventions, and measured again at 767bc250. The margin is where the
  # leading chord stops being a coin toss: in eight DCML movements it is the
  # annotators' triad in 54% of the beats under 0.15 and in 62% of those from
  # 0.15 to 0.2; in the eight held out, 57% and 71%.
  TUNING = {
    # What a beat's notes weigh.
    weight_begun_inside_the_beat: 0.4,
    weight_stepped_through_on_the_beat: 0.6,
    weight_stepped_through_inside_the_beat: 0.4,
    weight_stepped_on_one_side: 0.75,

    # What a chord scores against them.
    non_chord_tone_cost: 0.4,
    # At 1.0 the G natural of Invention No. 12, bar 16, is still left out of I
    # over A; it is taken into V7/IV from 1.5.
    unexplained_chromatic_note_cost: 1.5,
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
    six_four_cost: 0.15,
    bass_weight_scale: 1.5,

    # What the path pays to change root, by the strength of the beat it changes on.
    root_change_cost: 0.3,
    root_change_scale: {100 => 0.25, 80 => 0.6, 60 => 1.0}.freeze,

    # The lead below which a chord's rival is too close to call.
    ambiguity_margin: 0.15,

    # The weight at which a note foreign to the chord and the key stops the beat being named.
    least_weight_of_a_foreign_note: 0.25
  }.freeze
end
