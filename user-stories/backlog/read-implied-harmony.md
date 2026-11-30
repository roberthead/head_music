<!--
metadata:
  created_at:   2026-11-29T17:20:09-08:00
  activated_at:
  planned_at:
  finished_at:
  updated_at:   2026-11-29T17:20:09-08:00
-->

# Story: Read Implied Harmony

## Summary

AS a consumer of the gem analyzing two-voice tonal writing
I WANT the chord each beat implies, read through its passing and neighbor tones
SO THAT guidelines can ask about chord tones, progressions, and harmonic sequences instead of inferring them from intervals

## Acceptance Criteria

- An analysis class answers, for a span of a two-voice flow, the chord implied and which sounding notes are chord tones
- It reduces nonharmonic tones first and chooses a harmonic rhythm; planning decides how, with sources
- Measured on the four invention fixtures: the share of beats it names, against the 10% `Sonority` names today
- `EighteenthCenturyDissonanceTreatment` reads "chord tone" from it in place of "reached and left by leap", and the named Bach exceptions it explains are removed from the spec one by one
- `SequenceFinder` can report a harmonic sequence by root motion
- CHANGELOG entry under Unreleased

## Notes

Proposed on 2026-11-28 by the planners of [free-species-with-sequence-guide](../done/free-species-with-sequence-guide.md) and [eighteenth-century-two-voice-counterpoint-guide](../done/eighteenth-century-two-voice-counterpoint-guide.md), which both stopped at the same wall.

### The measurements that deferred it

- `Sonority` names a triad or seventh chord in 19 of 190 beats of the four invention fixtures, in 43 after dropping nonharmonic tones, and two beats in a row 23 times in 189.
- For sequences: a chord for 1 of 63 statements, 18 of 126 half statements, 38 of 252 quarter statements.

Two voices spell harmony through passing tones, so a progression rule has nothing to stand on until this exists.

### What waits on it

- Bach's named exceptions under the dissonance guideline: the seventh of V of G in Invention 1 bar 8, compound lines (Invention 1 bar 21, Invention 8 bars 15, 19, 22), the pedal trill in Invention 4 bars 29-33
- Pedal points, the six-four rules, and progressions
- Harmonic sequences, such as a bass falling by fifths under a two-note model, which the melodic finder refuses
- The suspension chain (7-6) as a contrapuntal sequence, which needs the two voices read as one pattern

### Size

Large and open-ended. Planning should cut a first slice, probably chord tones by the beat on the four fixtures.

## Implementation Plan

[to be filled in by /stories plan]
