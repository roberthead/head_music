# Module for guides
module HeadMusic::Style::Guides; end

# Free species harmony that also asks for an imitative opening. A guide of
# its own, because a composite holds guides and not items.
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
