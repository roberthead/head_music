<!--
metadata:
  created_at:   2026-11-29T17:20:09-08:00
  activated_at:
  planned_at:
  finished_at:
  updated_at:   2026-11-29T17:20:09-08:00
-->

# Story: Eighteenth-Century Background Craft

## Summary

AS a student writing two-voice counterpoint in eighteenth-century style
I WANT the guide to notice poor craft as well as wrong notes
SO THAT a line that is rhythmically sound and melodically absurd does not grade 1.0

## Acceptance Criteria

### Secondary items

Each has a page in Kennan and is measured on the fifteen inventions before it is adopted; an item Bach breaks freely is left out or configured.

- Direct fifths and octaves, with the cadence excepted (p. 20). The species item marks the leading tone over 5 to 1 in the bass, which this guide requires.
- Parallel fifths and octaves inside the bar (pp. 47, 64)
- A halt in both voices at once (pp. 16-17, 28). Fourteen of the fifteen inventions never pause more than a beat.
- The doubled leading tone (p. 23). Two strong-beat cases in the fifteen inventions.
- Two large leaps in one direction (p. 14). None in the inventions.
- The melodic augmented second (p. 12)

### Dissonance tightenings

Three places where `EighteenthCenturyDissonanceTreatment` is looser than Kennan, measured together on the fifteen inventions:

- A dissonance may not resolve into a tritone and stop. The tritone itself stays unmarked. (Kennan p. 20: "the dissonant diminished 5th is not resolved".)
- The essential fourth, minor seventh, and major second are refused where `Position#strong?` is true. (Kennan pp. 32, 44: the fourth "on a weak beat in a fast tempo or with a short time value", the second and seventh "very rarely".)
- A note with no neighbor on one side does not count as leapt to and from, so a passage cannot open or close on a fourth or a ninth unmarked.

### All of it

- No pinned Bach reading changes without the change being named in the spec
- Strings follow the `TAUGHT_LEAF_GUIDES` rule: secondary items render in English until [translate-shared-guide-text](translate-shared-guide-text.md)
- CHANGELOG entry under Unreleased

## Notes

Proposed on 2026-11-28 by the planner and the reviewer of [eighteenth-century-two-voice-counterpoint-guide](../done/eighteenth-century-two-voice-counterpoint-guide.md).

### Why it matters

The melody leaf holds `AllowEighteenthCenturyRhythmicValues` and `EndOnTonic` and nothing else. Neither leaf inherits the species cores, because every `MELODIC_CORE` item marks Bach. The reviewer's advice was to land this before a release note presents the guide as complete.

### Left out on purpose

`AvoidCrossingVoices`: Bach crosses in five of the fifteen inventions, and Kennan's only words on it are an exercise direction (p. 37).

### Measuring

The earlier measurements read Humdrum encodings of the fifteen inventions from a session scratchpad; none is in the repository. Planning has to fetch them again or build whole-piece fixtures.

## Implementation Plan

[to be filled in by /stories plan]
