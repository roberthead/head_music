# Module for guides
module HeadMusic::Style::Guides; end

# One voice of three in first species, from Salzer and Schachter, Counterpoint
# in Composition, pp. 25-38.
class HeadMusic::Style::Guides::ThreePartFirstSpeciesMelody < HeadMusic::Style::Guides::SpeciesMelody
  # The usable intervals include "major and minor sixths" (p. 4).
  SINGABLE_INTERVALS = %w[P1 m2 M2 m3 M3 P4 P5 m6 M6 P8].freeze

  gate_items(*MELODIC_GATES)

  # A tie is "possible" in first species and limited to two (p. 19), so the
  # rhythm is held by the rule that admits one.
  primary_items(
    HeadMusic::Style::Guidelines::OnePerBarWithTies,
    HeadMusic::Style::Guidelines::LimitTies.with(maximum: 2)
  )

  # How a voice begins and ends is the harmony guide's to judge, as a chord:
  # an upper voice may open on the third and close on the third or fifth, and
  # the bass may leap to its final (pp. 32-34). So the rules that hold a line
  # to the tonic, to a perfect consonance, and to a step into its final are
  # left out, with the two that ask what happens within a bar.
  secondary_items(
    *MOVING_MELODIC_CRAFT,
    except: [
      HeadMusic::Style::Guidelines::AlwaysMove,
      HeadMusic::Style::Guidelines::EndOnTonic,
      HeadMusic::Style::Guidelines::NoRestsAfterNote,
      HeadMusic::Style::Guidelines::NoteFillsFinalBar,
      HeadMusic::Style::Guidelines::SingableIntervals,
      HeadMusic::Style::Guidelines::StartOnPerfectConsonance,
      HeadMusic::Style::Guidelines::StepUpToFinalNote
    ]
  )
  secondary_items(
    HeadMusic::Style::Guidelines::SingableIntervals.with(ascending: SINGABLE_INTERVALS, descending: SINGABLE_INTERVALS)
  )
end
