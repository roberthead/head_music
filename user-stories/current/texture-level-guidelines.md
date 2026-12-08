<!--
metadata:
  created_at:   2026-12-08T09:39:19-08:00
  activated_at: 2026-12-08T09:40:05-08:00
  planned_at:
  finished_at:
  updated_at:   2026-12-08T09:57:35-08:00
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
- One assessment answers for a whole exercise. Its grade is half melody and half harmony, however many voices the student wrote: the geometric mean of the texture's harmony grade and the combined melody grade of the written voices. A cantus firmus voice is not graded.
- A per-voice item in a harmony guide, such as dissonance treatment, is assessed for each written voice, and its marks pool into the one harmony grade.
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

### Decisions

Settled with Rob on 2026-12-08.

1. **What a per-voice guide sees.** A texture-level guideline finds its faults across the flow, and a per-voice assessment filters them to the marks that touch the voice. One implementation serves both kinds of guide.
2. **The cantus-less guides keep a per-voice assessment.** `guide.assess(voice)` stays, as the filtered view from decision 1, and the flow-level assessment is added beside it.
3. **Per-voice items pool into the one harmony grade.** A harmony guide is a mixed list. `EighteenthCenturyHarmony` holds texture items (parallels, direct perfect consonances, `PreferImperfect`), per-voice items (dissonance treatment, `AuthenticCadence`, `BarCount`), and per-voice gates (`SetAgainstAnotherVoice`, `MinimumNotes.with(3)`).
   - A per-voice rubric item is assessed for each written voice, and the marks pool into one item assessment, scored as one guideline that found all of them.
   - A gate must pass for every written voice, so the voices' gate fitnesses multiply.
   - A flow with a per-voice fault in each voice therefore scores lower than either voice does today. That is accepted.
   - A texture-level guideline's fitness is the product of its marks' fitnesses. Only four guidelines override `fitness_denominator`: `Diatonic`, `MaximumNotes`, and `BarCount` count the voice's own notes, and `EighteenthCenturyDissonanceTreatment` counts the flow's bars.
4. **The exercise grade is half melody and half harmony, however many voices are written.** The melody grade is the geometric mean of the written voices' melody grades, and the exercise grade is the geometric mean of that and the harmony grade.
5. **Which voices the student wrote.** Every voice whose role is not cantus firmus, unless the caller names them with `voices:`, as `HarmonyReader` takes them. The override covers an exercise that adds one voice to a given setting whose voices have no cantus role.

### Relation to other stories

- This story lands ahead of `three-part-first-species-guide`, whose chord rules (incomplete chords, spacing, doubling) have no owning voice. It settles that story's first decision, "who carries a chord's fault": the texture does.
- The chord reader that story needs, which gives all the notes sounding in a bar from the lowest up, is not part of this one. Here the texture is read pair by pair.

## Implementation Plan

[to be filled in by /stories plan]
