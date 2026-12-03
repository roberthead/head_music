# Module for guides
module HeadMusic::Style::Guides; end

# Rules for each line of eighteenth-century free counterpoint, as in Bach's
# two-part inventions. It teaches the style's note values and their placement
# in the meter. Its items are Kennan's and not the species' melodic core,
# whose rules of range, leap, and motion Bach's lines break on purpose. In
# the background it asks for Kennan's melodic craft: no augmented second
# outside a diminished seventh chord, no two large leaps one way, and leaps
# one way that outline a chord.
class HeadMusic::Style::Guides::EighteenthCenturyMelody < HeadMusic::Style::Guides::Base
  def self.category
    :melody
  end

  gate_items HeadMusic::Style::Guidelines::MinimumNotes.with(3)
  primary_items HeadMusic::Style::Guidelines::AllowEighteenthCenturyRhythmicValues
  secondary_items(
    HeadMusic::Style::Guidelines::EndOnTonic,
    HeadMusic::Style::Guidelines::AvoidAugmentedSeconds,
    HeadMusic::Style::Guidelines::AvoidConsecutiveLargeLeaps,
    HeadMusic::Style::Guidelines::OutlineChordsWithLeaps
  )
end
