class HeadMusic::Analysis::HarmonyReader
  # How well a chord fits one beat: the weight it matches, less the weight it
  # leaves unmatched, less for each member not sounding and for what the
  # chord costs in its key. The fifth is missed least: "the root must
  # ordinarily be present" and "the third of the chord is a highly necessary
  # member" (Kennan, p. 22). A seventh chord needs its seventh, and more of
  # it than a passing note gives. The bass favors the chord whose root it is
  # and, a little, the one whose third.
  class Fit
    ABSENCE_COSTS = %i[absent_root_cost absent_third_cost absent_fifth_cost absent_seventh_cost].freeze
    BASS_BONUSES = %i[bass_on_root_bonus bass_on_third_bonus].freeze
    SEVENTH = 3

    def initialize(weights, bass_number: nil, bass_weight: 0.0)
      @weights = weights
      @total = weights.sum
      @bass_number = bass_number
      @bass_weight = bass_weight
    end

    def score(candidate)
      numbers = candidate.chord.pitch_class_numbers
      matched = numbers.sum { |number| @weights[number] }
      matched - TUNING[:non_chord_tone_cost] * (@total - matched) - absence(numbers) - candidate.cost + bass_bonus(numbers)
    end

    private

    def absence(numbers)
      numbers.each_with_index.sum { |number, member| absent?(number, member) ? TUNING[ABSENCE_COSTS[member]] : 0.0 }
    end

    def absent?(number, member)
      weight = @weights[number]
      (member == SEVENTH) ? weight < TUNING[:least_weight_of_a_seventh] : weight.zero?
    end

    def bass_bonus(numbers)
      bonus = BASS_BONUSES[numbers.index(@bass_number) || SEVENTH]
      bonus ? @bass_weight * TUNING[bonus] : 0.0
    end
  end
end
