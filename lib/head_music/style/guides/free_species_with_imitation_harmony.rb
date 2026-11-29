# Module for guides
module HeadMusic::Style::Guides; end

# Free species harmony that also teaches the imitative opening: the second
# voice enters with the first voice's opening. A guide of its own, because a
# composite holds guides and not items; free_species_with_imitation pairs it
# with free_species_melody.
#
# Configured with bars:, as FreeSpeciesHarmony is, and with offset:, kind:,
# transposition:, and changes:, which go to ImitativeOpening.
class HeadMusic::Style::Guides::FreeSpeciesWithImitationHarmony < HeadMusic::Style::Guides::FreeSpeciesHarmony
  def self.items_by_tier(
    bars: nil, offset: nil, kind: nil,
    transposition: HeadMusic::Style::Guidelines::ImitativeOpening::DEFAULT_TRANSPOSITIONS,
    changes: HeadMusic::Style::Guidelines::ImitativeOpening::DEFAULT_CHANGES
  )
    inherited = super(bars: bars)
    normalize(
      gate: inherited[:gate],
      primary: [
        *inherited[:primary],
        HeadMusic::Style::Guidelines::ImitativeOpening.with(offset: offset, kind: kind, transposition: transposition, changes: changes)
      ],
      secondary: inherited[:secondary]
    )
  end
end
