# Module for guides
module HeadMusic::Style::Guides; end

# Three voices in first species, from Salzer and Schachter, Counterpoint in
# Composition, pp. 25-38.
#
# The harmonic core of the two-part guides measures every pair of voices alike,
# and three voices are not three pairs: a fourth is consonant between the upper
# voices, similar motion into a fifth is allowed an inner voice, and thirds and
# sixths are to predominate between the outer voices only. So this guide holds
# rules of the chord and of the outer and inner voices in the core's place, and
# keeps from it what does hold of any pair.
class HeadMusic::Style::Guides::ThreePartFirstSpeciesHarmony < HeadMusic::Style::Guides::SpeciesHarmony
  gate_items(*HARMONIC_GATES, HeadMusic::Style::Guidelines::VoiceCount.with(3))

  primary_items(
    HeadMusic::Style::Guidelines::ConsonantChords,
    HeadMusic::Style::Guidelines::FrameWithTonicChords,
    HeadMusic::Style::Guidelines::LeadingToneCadence,
    HeadMusic::Style::Guidelines::AvoidTripledTones,
    HeadMusic::Style::Guidelines::AvoidOpenFifthChords,
    HeadMusic::Style::Guidelines::LimitConsecutiveIncompleteChords.with(maximum: 2),
    HeadMusic::Style::Guidelines::LimitOuterVoiceSpacing,
    HeadMusic::Style::Guidelines::KeepUpperVoicesWithinOctave,
    HeadMusic::Style::Guidelines::AvoidCrossRelations,
    HeadMusic::Style::Guidelines::NoUnisonsInMiddle,
    HeadMusic::Style::Guidelines::AvoidDoubledLeadingTone.with(passing: false)
  )

  secondary_items(
    HeadMusic::Style::Guidelines::NoParallelPerfectOnDownbeats,
    HeadMusic::Style::Guidelines::LimitSimilarMotionToPerfection,
    HeadMusic::Style::Guidelines::PreferImperfectOuterIntervals,
    HeadMusic::Style::Guidelines::LimitParallelImperfectConsonances.with(maximum: 3),
    HeadMusic::Style::Guidelines::AvoidCrossingVoices,
    HeadMusic::Style::Guidelines::AvoidOverlappingVoices
  )
end
