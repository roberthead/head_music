<!--
metadata:
  created_at:   2026-12-08T09:39:19-08:00
  activated_at: 2026-12-08T09:40:05-08:00
  planned_at:
  finished_at:
  updated_at:   2026-12-08T09:40:05-08:00
-->

# Story: Texture-Level Guidelines

## Summary

AS a developer grading an exercise in which the student wrote more than one voice
I WANT the rules about how voices sound together to be assessed once, for the texture
SO THAT a fault between two voices is reported once, not once in each voice's assessment

## Acceptance Criteria

- A texture-level guideline assesses a flow, not a voice. It reports each fault once, in a mark that covers the notes of every voice involved.
- `EighteenthCenturyHarmony` and `FreeSpeciesHarmony` can be assessed for a flow. The flow in the Notes probe draws each of its faults once.
- A texture-level guideline still serves a guide that grades one voice against a cantus firmus: the voice sees the marks that touch its own notes. The seven species harmony guides give the same grade and the same marks as before, and the corpus snapshot does not move.
- A guideline whose fault has an owner stays per voice. The dissonance-treatment guidelines, which mark only the graded voice's own notes, are the model.
- Every guideline that reads a companion voice is classified as texture-level or per-voice, and the story records the reason for each one left per voice.
- One assessment answers for a whole exercise: the texture's harmony grade together with a melody grade for each voice the student wrote. A cantus firmus voice is not graded.
- In a flow of three voices, a migrated pairwise guideline measures every pair of voices, not only the pair that includes the cantus firmus.
- The CHANGELOG marks each change to the public assessment API as **Breaking.**

## Notes

### What the guides do today

Each finding was probed on 2026-12-08 against `main` at `f84c3627`.

- **A shared fault is reported in both voices.** A five-bar flow of two whole-note voices (`c d e d c` over `C G A G C`) was graded voice by voice.
  - Under `EighteenthCenturyHarmony`, both voices score 0.915 and carry the same three marks at the same positions: `NoParallelPerfectOnDownbeats`, `PreferImperfect`, and `AvoidDirectPerfectConsonances`.
  - Under `FreeSpeciesHarmony`, the two voices again carry identical marks, for seven guidelines.
- **Nothing grades a flow.** A guideline is built with one voice (`Guideline#initialize(voice, **options)`), and `GuideItemAssessment` and `GuideAssessment` each belong to one voice. `CompositeAssessment` combines several guides for one voice, not several voices for one exercise.
- **A mark can already cover several voices.** `Mark` holds any set of voice events. `ConsonantDownbeats` marks both notes of a dissonant pair, the cantus firmus's note included, and `NoParallelPerfect` marks all four notes.
- **Guidelines read one pair.** `HarmonicContext#interval_with_cantus` measures the graded voice against `VoiceContext#cantus_firmus`, which is the voice whose role says so, or else the first other voice. 32 of the 88 guidelines read a companion voice in some way.
- **Some shared guidelines sit in both kinds of guide.** `NoParallelPerfectOnDownbeats` and `PreferImperfect` are in the species harmony core and in `EighteenthCenturyHarmony`.

### Decisions to settle before planning

1. **What a per-voice guide sees.** *Recommendation:* a texture-level guideline finds its faults across the flow, and a per-voice assessment filters them to the marks that touch the voice. One implementation then serves both kinds of guide.
2. **Whether the cantus-less guides keep a per-voice assessment.** `guide.assess(voice)` on `EighteenthCenturyHarmony` works today and consumers may call it. *Recommendation:* keep it, as the filtered view from decision 1, and add the flow-level assessment beside it.
3. **Grade arithmetic.** A guideline's fitness is the product of its marks' fitnesses, some of them scored against an opportunity count taken from one voice. The plan must say what the count is for a texture, and whether the texture's grade for the probe flow stays 0.915.
4. **How the exercise grade combines.** `CompositeAssessment` takes the geometric mean of its members. *Recommendation:* the same rule one level up, over the texture's grade and each written voice's melody grade.
5. **Which voices the student wrote.** *Recommendation:* every voice whose role is not cantus firmus.

### Relation to other stories

- This story lands ahead of `three-part-first-species-guide`, whose chord rules (incomplete chords, spacing, doubling) have no owning voice. It settles that story's first decision, "who carries a chord's fault": the texture does.
- The chord reader that story needs, which gives all the notes sounding in a bar from the lowest up, is not part of this one. Here the texture is read pair by pair.

## Implementation Plan

[to be filled in by /stories plan]
