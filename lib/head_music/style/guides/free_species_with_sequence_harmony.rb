# Module for guides
module HeadMusic::Style::Guides; end

# Free species harmony that also asks for a sequence, which the species
# guides have the student avoid (Salzer and Schachter, Counterpoint in
# Composition, pp. 9, 353). A guide of its own, because a composite holds
# guides and not items.
class HeadMusic::Style::Guides::FreeSpeciesWithSequenceHarmony < HeadMusic::Style::Guides::FreeSpeciesHarmony
  def self.items_by_tier(
    bars: nil, statements: HeadMusic::Style::Guideline::SequenceSettings::DEFAULT_STATEMENTS,
    offset: nil, kind: nil, transposition: nil, direction: nil
  )
    inherited = super(bars: bars)
    normalize(
      gate: inherited[:gate],
      primary: [
        *inherited[:primary],
        HeadMusic::Style::Guidelines::SequentialPassage.with(
          statements: statements, offset: offset, kind: kind, transposition: transposition, direction: direction
        )
      ],
      secondary: [*inherited[:secondary], HeadMusic::Style::Guidelines::AvoidOverlongSequences]
    )
  end
end
