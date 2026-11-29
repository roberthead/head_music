# Module for guides
module HeadMusic::Style::Guides; end

# Free species harmony that also teaches the sequence: one of the voices
# restates a pattern at once at a new pitch level. It rewards what the
# species guides have the student avoid (Salzer and Schachter, Counterpoint
# in Composition, pp. 9, 353). A guide of its own, because a composite holds
# guides and not items; free_species_with_sequence pairs it with
# free_species_melody.
#
# Configured with bars:, as FreeSpeciesHarmony is, and with statements:,
# offset:, kind:, transposition:, and direction:, which go to
# SequentialPassage.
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
