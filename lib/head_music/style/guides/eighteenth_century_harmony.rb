# Module for guides
module HeadMusic::Style::Guides; end

# Rules for two voices in eighteenth-century free counterpoint, neither of
# them a cantus firmus. It teaches the style's treatment of dissonance, on
# strong beats as on weak ones, and the authentic cadence. Its items are
# Kennan's and not the species' harmonic core: consonant downbeats and
# contrary approaches to perfect intervals contradict what the style does.
# In the background it asks for Kennan's two-voice craft: no direct or
# parallel perfect consonances, no leading tone doubled on a strong beat, and
# one voice kept moving.
#
# Configured with bars: an Integer or Range of bars, background as it is in
# FreeSpeciesHarmony, and with imitation: and sequence:, each a Hash of
# settings that asks for an imitative opening or a sequence, as an invention
# has both.
class HeadMusic::Style::Guides::EighteenthCenturyHarmony < HeadMusic::Style::Guides::Base
  extend HeadMusic::Style::Guides::ImitationAndSequence

  def self.category
    :harmony
  end

  def self.items_by_tier(bars: nil, imitation: nil, sequence: nil)
    normalize(
      gate: [HeadMusic::Style::Guidelines::SetAgainstAnotherVoice, HeadMusic::Style::Guidelines::MinimumNotes.with(3)],
      primary: [
        HeadMusic::Style::Guidelines::EighteenthCenturyDissonanceTreatment,
        HeadMusic::Style::Guidelines::AuthenticCadence,
        imitative_opening(imitation),
        sequential_passage(sequence)
      ],
      secondary: [
        HeadMusic::Style::Guidelines::NoParallelPerfectOnDownbeats,
        HeadMusic::Style::Guidelines::PreferImperfect,
        HeadMusic::Style::Guidelines::AvoidDirectPerfectConsonances,
        HeadMusic::Style::Guidelines::AvoidParallelPerfectWithinBar,
        HeadMusic::Style::Guidelines::AvoidDoubledLeadingTone,
        HeadMusic::Style::Guidelines::KeepOneVoiceMoving,
        overlong_sequences(sequence),
        (HeadMusic::Style::Guidelines::BarCount.with(bars) if bars)
      ]
    )
  end
end
