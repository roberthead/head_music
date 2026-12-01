<!--
metadata:
  created_at:   2026-11-29T17:20:09-08:00
  activated_at: 2026-11-30T18:49:48-08:00
  planned_at:
  finished_at:
  updated_at:   2026-11-30T18:49:48-08:00
-->

# Story: Eighteenth-Century Imitation and Sequence

## Summary

AS a consumer of the gem grading an invention-style exercise
I WANT the eighteenth-century guide to ask for an imitative opening and a sequence
SO THAT one guide can state what an invention needs, where today only the free species guides can ask for either and never for both

## Acceptance Criteria

- `eighteenth_century_harmony` takes `imitation:` and `sequence:`, each a Hash of that guideline's settings, and adds `ImitativeOpening` or `SequentialPassage` to its primary tier when given
- `Guide.get("eighteenth_century_counterpoint").with(imitation: {offset: 1, kind: :tonal}, sequence: {statements: 3, direction: :descending})` passes each Hash to the harmony leaf
- With `sequence:`, `AvoidOverlongSequences` joins the secondary tier with its limit raised to the statements asked for, as `free_species_with_sequence_harmony` does
- A guide configured with neither is the guide as it is today
- A repertoire check of `SequenceFinder` on a whole invention, including an episode built on the tail of a subject
- Both guidelines' strings are already translated; any new string follows the `TAUGHT_LEAF_GUIDES` rule
- CHANGELOG entry under Unreleased

## Notes

Proposed by the planner of [eighteenth-century-two-voice-counterpoint-guide](../done/eighteenth-century-two-voice-counterpoint-guide.md) on 2026-11-28.

### Why Hashes

Separate leaves, as the free species guides have, cannot ask for both, and an invention wants both. Flat keywords collide: `offset:`, `kind:`, and `transposition:` belong to both guidelines.

### What is already done

`AvoidOverlongSequences.with(limit:)` exists and the free species sequence guide uses it (2026-11-29). `ImitativeOpening` takes `kind: :tonal` and scores a tonal answer in full.

### Tried and dropped

Adding bar 18 to the opening fixture of Invention 4 (2026-11-29). It explains the F4 at 17:3:240, and the fixture's new last note, the bass D2 at 18:3:240, is then marked instead: a passing tone to the E2 of bar 19. Bars 19 to 26 offer no stop where both voices come to rest, so the excerpt keeps its one named exception.

### Known limits to plan around

- `Sequence#in_key?` reads the key signature, so a sequence in the dominant or one with a raised leading tone reads as leaving the key.
- Bach passes Kennan's limit of three statements twice in Invention 1. A guide that grades repertoire should set the limit, or leave the item out.
- The sequence finder reads an episode built on a subject's tail correctly only since `1720118c`; that is what the repertoire check is for.

## Implementation Plan

[to be filled in by /stories plan]
