<!--
metadata:
  created_at:   2026-12-08T09:39:19-08:00
  activated_at: 2026-12-08T09:40:05-08:00
  planned_at:   2026-12-08T10:03:39-08:00
  finished_at:  2026-12-08T14:19:43-08:00
  updated_at:   2026-12-08T14:19:43-08:00
-->

# Story: Texture-Level Guidelines

## Summary

AS a developer grading an exercise in which the student wrote more than one voice
I WANT the rules about how voices sound together to be assessed once, for the texture
SO THAT a fault between two voices is reported once, not once in each voice's assessment

## Acceptance Criteria

- A texture-level guideline assesses a flow, not a voice. It reports each fault once, in a mark that covers the notes of every voice involved.
- A texture-level guideline gives the same marks whichever voice of a pair it is asked about. A spec holds every texture-level guideline to this over the fifteen Bach inventions and the published two-voice examples.
- `EighteenthCenturyHarmony` and `FreeSpeciesHarmony` can be assessed for a flow. The flow in the Notes probe draws each of its faults once.
- A texture-level guideline still serves a guide that grades one voice against a cantus firmus: the voice sees the marks that touch its own notes. Where a grade or a mark of an existing guide moves, the movement is named in the story and defended as music; sameness is not required (Rob, 2026-12-08). The corpus snapshot is regenerated only for rows whose movement is so defended.
- A guideline whose fault has an owner stays per voice. The dissonance-treatment guidelines, which mark only the graded voice's own notes, are the model.
- Every guideline that reads a companion voice is classified as texture-level or per-voice, and the story records the reason for each one left per voice.
- One assessment answers for a whole exercise. Its grade is half melody and half harmony, however many voices the student wrote: the geometric mean of the texture's harmony grade and the combined melody grade of the written voices. A cantus firmus voice is not graded.
- A per-voice item in a harmony guide, such as dissonance treatment, is assessed for each written voice, and its marks pool into the one harmony grade.
- The length of a flow is a fault of the texture. A flow of the wrong length draws one `BarCount` mark in a flow-level harmony assessment, not one for each written voice.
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

### Approach

A guideline declares whether it judges a voice or the texture. A texture-level guideline analyses one pair of voices and must give the same marks whichever of the two it is asked about, so a flow-level assessment runs it once for each pair, and a per-voice assessment runs it as it does today. A flow-level assessment of a harmony guide pools the per-voice items of every written voice with the texture items into one rubric, and a flow-level assessment of a composite takes the geometric mean of the melody grade and the harmony grade.

The closest existing feature is the composite: `CompositeGuide` and `CompositeAssessment` stand beside the leaf classes and answer the same protocol, held together by the shared examples in `spec/support/shared_examples_for_assessments.rb`. The flow-level assessment follows that pattern.

### What the measurement found

On 2026-12-08, at `a4831833`, each harmony guide was run over the fifteen Bach inventions in `spec/fixtures/notation/kern/`, once for each voice, and the marks of the two runs were compared.

- **The same marks from either voice:** `ApproachPerfectionContrarily`, `AvoidCrossingVoices`, `AvoidDirectPerfectConsonances`, `AvoidParallelPerfectWithinBar`, `ConsonantDownbeats`, `NoParallelPerfectOnDownbeats`, `NoParallelPerfectWithSyncopation`, `NoStrongBeatUnisons`, `NoUnisonsInMiddle`, `OneToOne`, `PreferContraryMotion`. `PreferImperfect` drew no mark there and gave the same mark from either voice in the Notes probe.
- **Different marks on notes of both voices:** `KeepOneVoiceMoving` (1 flow) and `NoParallelPerfectAcrossBarline` (3 flows of 9 with marks). These depend on which voice asks.
- **Marks on the asking voice's own notes only:**
  - A fault of the pair: `AuthenticCadence`, `ClausulaVera`, `IndependentTextures`, `AvoidOverlappingVoices`.
  - A fault of the voice: `EighteenthCenturyDissonanceTreatment`, `FreeDissonanceTreatment`, `FloridDissonanceTreatment`, `EmbellishedSuspensionTreatment`, `SuspensionTreatment`, `WeakBeatDissonanceTreatment`, `SecondSpeciesBreak`.
- **No marks in the inventions:** `AvoidDoubledLeadingTone`, `BeginCambiataOnDownbeat`, `ContinueAfterDoubleNeighbor`, and the gates. `ImitativeOpening`, `SequentialPassage`, and the overlong-sequence item were not run, since they need configuration.

### Steps

1. **Capture the grades before the first edit.** Save, outside the repository, the marks and fitness of every registered guide for every voice of the corpus (`GuideGrading.rows`), the seven invention passages, and the fifteen whole inventions. Every later step diffs against this capture. Extend the measurement above to the published two-voice species examples, grading the cantus firmus voice as well, since `NoParallelPerfectAcrossBarline` is in four species guides.
2. **Let a guideline be given its companion.**
   - `lib/head_music/style/guideline.rb`: `initialize(voice, companion: nil, **options)`.
   - `lib/head_music/style/guideline/voice_context.rb`: `companion` answers the given voice, or else what `cantus_firmus` answers today.
   - Rename the readers that name the cantus firmus but mean the companion, across `harmonic_context.rb`, `voice_pair_dissonance.rb`, and the guidelines: `interval_with_cantus` to `interval_with_companion`, and the `*_with_cantus_at?` pair likewise. This is one commit with no behavior change.
3. **Declare the scope.** New `lib/head_music/style/guideline/scope.rb`, extended into `Guideline` the way `Strength` is: `scope :texture`, with `:voice` the default, and `texture?`. Declare `scope :texture` on the twelve guidelines the measurement found symmetric.
4. **Assess an item for a flow.**
   - `Guideline.assess_flow(flow, guide_item, tier, voices:)` in `lib/head_music/style/guideline.rb`.
     - A texture item is analysed once for each pair of voices that includes a written voice, with the written voice asking.
     - A voice item is analysed once for each written voice, with the companion it has today.
     - The marks are joined, and the fitness is the product of the analyses' fitnesses.
   - `Guideline.assess(voice, guide_item, tier)` analyses a texture item against every other voice, not only the first. In a flow of two voices this is today's analysis.
   - `GuideItem#assess_flow` in `lib/head_music/style/guide_item.rb`.
   - `GuideItemAssessment` gains `voices`. `voice` stays, and is nil for a flow-level assessment.
5. **Assess a guide for a flow.**
   - `HeadMusic::Style::Guides::Assessment.assess_flow_items` in `lib/head_music/style/guides/assessment.rb`: the gates for every written voice, then the rubric.
   - `GuideAssessment.for_flow(guide, flow, voices:)` in `lib/head_music/style/guide_assessment.rb`, reusing the rubric arithmetic unchanged.
   - New `lib/head_music/style/flow_assessment.rb`, answering the protocol `CompositeAssessment` answers.
     - A harmony guide contributes its one flow-level assessment.
     - A melody guide contributes one `GuideAssessment` for each written voice.
     - The fitness is the geometric mean, over the categories, of the geometric mean within each category. When any member is unassessable it is computed from the gate factors, as `CompositeAssessment` does.
   - `assess_flow(flow, voices: nil)` on `Guides::Base`, `Guides::Configured`, and `Guides::CompositeGuide`. The written voices default to those whose role is not cantus firmus. A voice named in `voices:` that is not in the flow raises `ArgumentError`.
   - Add `flow_assessment.rb` and `scope.rb` to the load order in `lib/head_music.rb`.
6. **Move the pair faults that mark one voice's notes.** One commit for each guideline, each with its spec and its named movement in the capture: `AuthenticCadence`, `ClausulaVera`, `IndependentTextures`, and `AvoidOverlappingVoices` mark the notes of both voices and take `scope :texture`. `BarCount` takes it too, counting the bars of the flow, so a flow-level assessment marks a wrong length once. Only `EighteenthCenturyHarmony` and `FreeSpeciesHarmony` declare it. Decide `AvoidDoubledLeadingTone`, `ImitativeOpening`, `SequentialPassage`, and the overlong-sequence item the same way, after measuring them on a fixture that draws their marks.
7. **Settle the two that depend on which voice asks.** For `KeepOneVoiceMoving` and `NoParallelPerfectAcrossBarline`, read the differing flows in the score and make the analysis give the same answer from either voice. If that would move a species guide's grade for a counterpoint voice, stop and bring the rows to Rob (see Risks).
8. **Record the classification.** A table in this story of every guideline that reads a companion voice, with its scope and the reason for each one left per voice.
9. **Document.** README: a section on assessing a flow, beside the existing `guide.assess(voice)` example. CHANGELOG: an Unreleased entry for each change, written from the captured diff, with **Breaking.** only where a call valid in v24.0.0 answers differently.
10. **Check quality.** `bundle exec rake validate` by its exit status, `bundle exec rake` for coverage, and the RubyCritic grade of every touched file, `guideline.rb` and `voice_context.rb` first.

### Data model changes

- `GuideItemAssessment#voices`, and `voice` nil for a flow-level assessment.
- `HeadMusic::Style::FlowAssessment`, new.
- `Guideline.scope`, new class-level declaration.
- No change to `Mark`, to the registry, or to any locale file.

### Tests

- `spec/head_music/style/guideline/scope_spec.rb`: the default, the declaration, and a list of every guideline that reads a companion voice with its scope, so a new one cannot go unclassified.
- `spec/head_music/style/guide_texture_symmetry_spec.rb`: every texture-level guideline gives the same marks from either voice, over the fifteen inventions and the published two-voice examples.
- `spec/head_music/style/flow_assessment_spec.rb`, including the shared examples "a style assessment".
  - The Notes probe flow draws each fault once under `EighteenthCenturyHarmony` and `FreeSpeciesHarmony`.
  - A flow with a dissonance fault in each voice pools both into the harmony grade.
  - The grade is half melody and half harmony for two written voices and for three.
  - A gate failed by one written voice makes the flow unassessable.
  - `voices:` overrides the default, and a foreign voice raises.
- Three voices: a texture item measures all three pairs in a flow-level assessment and two in a per-voice one. Probe with a rest in each voice and with a silent companion.
- `guide_item_assessment_spec.rb` and `guide_assessment_spec.rb`: `voices`, and `for_flow`.
- Each guideline moved in steps 6 and 7: its marks cover both voices, pinned in its own spec.
- For each new clause, revert it and confirm an example fails.
- The corpus snapshot in `spec/fixtures/style/corpus_fitness.json` is not regenerated. A moved row is a finding.

### Risks and open questions

- **`NoParallelPerfectAcrossBarline` may not be able to become texture-level without moving a species grade.** It is in the second to fifth species guides, and it answers differently by voice in 3 of the 9 invention flows it marks. Step 1 measures it on the species examples, and the acceptance criteria leave the choice to Rob if the two conflict.
- **`BarCount` reads one voice.** It counts the bars of the asking voice and scores against that voice's note count. As a texture item it must count the flow's bars, which can move a per-voice grade where one voice of a flow is shorter than the other.
- **Marks widen.** The guidelines moved in step 6 keep their fitness, but a mark that gains the companion's notes can start earlier, and the invention spec pins start positions.
- **Per-voice assessment of a three-voice flow changes** for texture items, which measure every other voice where they measured one. The corpus has no three-voice flow, so only the new specs cover this.
- **RubyCritic sits on its floor.** `guideline.rb` and `voice_context.rb` each gain a concern.

## Classification

Every guideline that reads a companion voice, with the scope it has at the end of this story. 86 guidelines in all: 64 per-voice, 20 texture-level, 2 flow-level. Of the 64, 17 read another voice; `scope_spec.rb` finds them from the source and holds them to the list below, so a new one must be classified.

### Texture-level

Each gives the same marks from either voice of a pair, held by `guide_texture_symmetry_spec.rb` and the three invention files beside it.

| Guideline | How it got there |
|---|---|
| `ApproachPerfectionContrarily`, `AvoidCrossingVoices`, `AvoidDirectPerfectConsonances`, `AvoidParallelPerfectWithinBar`, `ConsonantDownbeats`, `NoParallelPerfectOnDownbeats`, `NoParallelPerfectWithSyncopation`, `NoStrongBeatUnisons`, `NoUnisonsInMiddle`, `PreferContraryMotion`, `PreferImperfect` | Measured symmetric as it stood; declared only. |
| `OneToOne` | Symmetric except when one voice is silent; now marks nothing then. |
| `AuthenticCadence`, `ClausulaVera`, `IndependentTextures`, `AvoidOverlappingVoices`, `AvoidDoubledLeadingTone`, `ImitativeOpening`, `SequentialPassage` | A fault of the pair that was marked on the asking voice's notes; the mark now covers both voices. |
| `NoParallelPerfectAcrossBarline` | Answered differently by voice; the analysis now reads the pair. Rob chose this over leaving it per-voice. |

### Flow-level

| Guideline | Reason |
|---|---|
| `BarCount` | The length belongs to the whole flow, so it is analysed once however many voices or pairs there are. |
| `KeepOneVoiceMoving` | A halt is found from the attacks of every voice. It marked only the asking voice's notes; the mark now covers every voice sounding in the span. |

### Left per-voice

| Guideline | Reason |
|---|---|
| `EighteenthCenturyDissonanceTreatment`, `FreeDissonanceTreatment`, `FloridDissonanceTreatment`, `EmbellishedSuspensionTreatment`, `SuspensionTreatment`, `WeakBeatDissonanceTreatment`, `ThirdSpeciesDissonanceTreatment`, `TripleMeterDissonanceTreatment`, `SecondSpeciesBreak` | The dissonant voice owns the fault: it must prepare, pass, or resolve, and only its own notes are marked. |
| `BeginCambiataOnDownbeat`, `ContinueAfterDoubleNeighbor` | The figure is the asking voice's own; the companion only says which of its notes are dissonant. They read it through the `DissonanceFigureDetection` mixin. |
| `StartOnPerfectConsonance` | A melody-guide item on the voice's first note; the other voices only say whether it is the bass. |
| `AvoidOverlongSequences` | One voice restates its own pattern too often, and it reads no other voice. It gave different fitness by voice in 7 of the 11 inventions it marks. |
| `AlwaysMove`, `StepOutOfUnison`, `ConsonantClimax` | Melody-guide items about the asking voice's own line; the companion only supplies context. |
| `OneToOneWithTies` | A melody-guide item that asks the counterpoint to cover each note of the cantus firmus. It is one-directional by design. |
| `SetAgainstAnotherVoice` | A gate on the asking voice: it has company or it does not. |
| `NoParallelPerfect` | The abstract parent of the parallel guidelines, which reads no voice itself; each subclass declares its own scope. |

## Implementation Notes

- **Movement against the baseline.** The capture taken before the first edit was byte-identical after the companion refactor and the flow-level core (8,720 rows). A third capture at the end confirmed the following across all 8,720 rows; the only item whose fitness moved anywhere is `NoParallelPerfectAcrossBarline`, and no other item changed its number of marks:
  - No counterpoint voice of a cantus firmus flow moved, in grade or in mark count.
  - Two cantus firmus voices moved in the corpus snapshot, in each of the sixteen guides that declare `NoParallelPerfectAcrossBarline`: `third_species_triple_meter_examples-0-v0` (five new marks) and `schenker_fifth_species_examples-0-v0` (one). Those 32 rows were regenerated and nothing else in the snapshot changed.
  - In the inventions, No. 10 rose from 0.236 to 0.382 for that guideline, and No. 6 kept its grade with the same two marks from both voices.
  - The mark on Salzer and Schachter's Example 5-21b widened from `4:1` to `3:1`, to take in the unison the voices leave.
- **The constructed triple-meter example was rewritten.** Checking those five marks showed each was a real parallel fifth, four of them between adjacent notes, and that the line was poor counterpoint besides: a seventh on a downbeat, fifths on consecutive downbeats, and half its intervals perfect. It is not a published example; it was written for the suite, since *Gradus* has no triple-meter species. Its counterpoint is now `z A B|A c d|e d c|B c d|e d c|d e f|e d c|B A B|c B A|G B ^c|d3|]`, which the triple-meter melody and harmony guides both grade 1.0. The snapshot moved for that example's two voices and no others (61 rows), and `sequence_finder_corpus_spec.rb` no longer has a three-statement sequence to exclude by name, since the old line held the only one.
- **The probe flow.** Flow-level, `EighteenthCenturyHarmony` grades it 0.915 and `FreeSpeciesHarmony` 0.642, each the grade either voice had alone, with each fault once.
- **A hang during the work.** A rewrite of `AvoidOverlappingVoices` called `placement_of` inside its walk and became roughly cubic. Because the guideline is in the species core, every agent's spec run stalled behind it for half an hour. The walk is now pinned by a call count.

### Left for the three-part story

A texture guideline is analysed once for each pair. Where the fault is not really pairwise, three voices count it more than once:

- `AuthenticCadence` and `ClausulaVera` would judge a cadence for each pair, such as a voice against a drone.
- `ImitativeOpening` and `SequentialPassage` ask whether something exists in the texture, so a pair without it is marked even when another pair has it.

A per-voice harmony item reads one companion, the cantus firmus or else the first other voice, so in three voices without a cantus firmus a pooled item such as dissonance treatment never measures some pairs, and the grade depends on the order of the voices. The review graded the same three lines 0.617 and 0.490 in two orders under `FreeSpeciesHarmony`. The three-part guide must say which voices a dissonance is measured against, most likely the bass.

The corpus has no three-voice flow, so nothing measured moves. `KeepOneVoiceMoving` had the same trouble and was moved to `scope :flow` in this story; that scope is the likely home for the imitation and sequence items too, once a three-voice guide asks for them.

## Review

2026-12-08, at `238703f3`. An independent reader reviewed the diff against `main`; each finding below was then checked in the source, and those marked *reproduced* were run again. `bundle exec rspec spec/head_music/style` passes (3,809 examples), and RuboCop is clean on the changed files. `rake validate` was not run for this review.

### Acceptance criteria

| # | Criterion | Verdict | Evidence |
|---|---|---|---|
| 1 | A texture guideline assesses a flow and reports each fault once | ✅ | `Guideline.assess_flow` (`lib/head_music/style/guideline.rb:59`), `Scope#analysis_pairs` (`guideline/scope.rb:38`); `flow_assessment_spec.rb:126,143` |
| 2 | The same marks from either voice, held by a spec | ✅ | `spec/support/texture_symmetry.rb` covers the 20 texture guidelines and `KeepOneVoiceMoving` over the fifteen inventions and eleven two-voice sources. It compares marks, not fitness, and does not reach `BarCount`. |
| 3 | The two cantus-less guides assess a flow; the probe draws each fault once | ✅ | The probe flow grades 0.915 and 0.642 with 3 and 7 faulted items, none repeated. |
| 4 | Still serves a per-voice guide; movement named and defended | ✅ | 77 snapshot rows moved, as the notes say: 61 for the rewritten triple-meter example and 16 for `schenker_fifth_species_examples-0-v0`. |
| 5 | An owned fault stays per voice | ✅ | The dissonance-treatment guidelines keep the default scope. |
| 6 | Every companion-reading guideline classified, reasons recorded | ⚠️ | The counts match the code (86: 64, 20, 2). See findings 3 and 4. |
| 7 | Half melody, half harmony; a cantus firmus is not graded | ✅ | `flow_assessment.rb:53`; `flow_assessment_spec.rb:180,197,240` |
| 8 | Per-voice items pool into the one harmony grade | ✅ | `flow_assessment_spec.rb:160,214` |
| 9 | One `BarCount` mark for a flow | ✅ | `bar_count_spec.rb:142`, pinned for the item and not through a harmony guide. |
| 10 | Three voices measure every pair | ✅ | `guideline_spec.rb:55`. Finding 1 is a defect in what each pair then counts. |
| 11 | CHANGELOG marks each public change **Breaking.** | ⚠️ | The tags present are right. See finding 2. |

### Findings

Nothing blocks `finish` for two-voice flows. Findings 2 to 4 are small and belong to this story's own criteria.

1. **A faster third voice multiplies a pair's marks.** *Reproduced.* `HarmonicContext#positions` (`guideline/harmonic_context.rb:54`) reads the attacks of every voice, so `harmonic_intervals` measures the pair once for each attack of a third voice. Two whole-note voices with one crossing and one unison draw 1 mark each at 0.618 from `AvoidCrossingVoices` and `NoUnisonsInMiddle`, alone or over a whole-note third voice, and 4 marks each at 0.146 over a third voice in quarters. `pair_positions`, beside it, is the reader a pairwise guideline wants. The behavior predates the branch, but the story makes three-voice pairs a criterion and does not list this under "Left for the three-part story".
2. **CHANGELOG.**
   - *Reproduced.* `BarCount.limits` took a Range in v24.0.0 and now takes the config hash; `BarCount.limits(8..12)` raises `NoMethodError`. No entry.
   - The `BarCount` entry says it now "measures the flow and not the asking voice". v24.0.0 already counted bars across the voices; what changed is the marks, the over-length score, and the tied final note.
   - The `NoParallelPerfectAcrossBarline` entry says no counterpoint voice's grade or marks change. That holds for the corpus. The reviewer's fuzz against a whole-note cantus that repeats a pitch lost a counterpoint mark in 16 of 300 flows, through the restruck-pitch clause the same entry describes. (Not rerun here.)
   - "Grades do not change" in the `AvoidOverlappingVoices` entry holds for two voices only.
   - Unlisted additions: `CompositeAssessment#voices`, `assess_flow_items`, and `Guideline.companions_of` and `.analysis_pairs`, which are public through `extend Scope`.
3. **The scope spec does not catch an unclassified guideline.** `scope_spec.rb:78,83` pins the texture and flow lists exactly, but a new guideline that reads the companion and keeps the default `:voice` passes. The plan's Tests section promised a list "so a new one cannot go unclassified".
4. **The classification table names a module, not its guidelines.** `DissonanceFigureDetection` is a mixin. `BeginCambiataOnDownbeat` and `ContinueAfterDoubleNeighbor` include it, and `ThirdSpeciesDissonanceTreatment` and `TripleMeterDissonanceTreatment` inherit from `WeakBeatDissonanceTreatment`; none of the four is named.
5. **Pooled per-voice items depend on voice order in three voices.** A per-voice item's companion is the cantus firmus or else the first other voice (`guideline/voice_context.rb:17`). The reviewer graded the same three lines 0.617 in one order and 0.490 in another under `FreeSpeciesHarmony.assess_flow`. The mechanism is confirmed in the source; the figures were not rerun. It predates the branch and is likewise missing from "Left for the three-part story".
6. **`voices: []` below `FlowAssessment` raises `NoMethodError`.** *Reproduced* for `Guideline.assess_flow`; `GuideItem#assess_flow` and `GuideAssessment.for_flow` share the path. Only `FlowAssessment` raises the `ArgumentError`.
7. **An empty or all-rest voice without a cantus role zeroes the flow** on `MinimumNotes`, unless the caller names `voices:`. Decision 5 implies it; it is worth a line in the README or a deliberate choice.
8. **Two clauses are unpinned.** The reviewer's mutations survived the style suite for the `companion.lowest_pitch <=> lowest_pitch` fallback at `authentic_cadence.rb:56` and for `wrong_sides` in `avoid_overlapping_voices.rb:32`, where an always-both-sides version passes. (Not rerun here.)
9. **Small.** Comments at `harmonic_context.rb:4,26,33,46` and `dissonance_figure_detection.rb:4` still say "cantus firmus" where the code reads the companion. `guide_texture_symmetry_spec.rb:9` asserts a bare `eq 21`. The three-voice specs use whole notes only, which is why finding 1 does not surface.

### Resolved after the review

Rob accepted the recommendations on 2026-12-08. Each new spec was checked by reverting its clause.

- **Finding 1, fixed.** `harmonic_intervals` reads `pair_positions`, so a pair is measured where its own voices attack. Pinned in `guideline_spec.rb` with a third voice in quarters.
- **Finding 2, fixed.** The CHANGELOG names the `BarCount.limits` change, says what changed in `BarCount`, limits its "no change" claims to the published examples and to two voices, and lists the additions.
- **Finding 3, fixed.** `scope_spec.rb` finds from the source every per-voice guideline that calls a reader of another voice and holds them to a list of seventeen.
- **Finding 4, fixed.** The table names the four guidelines, and `StartOnPerfectConsonance`, which the new spec found.
- **Finding 5, deferred** to "Left for the three-part story": which voices a per-voice dissonance is measured against is that guide's decision.
- **Finding 6, fixed.** `Guideline.assess_flow` raises `ArgumentError` for no written voices.
- **Finding 7, documented** in the CHANGELOG entry for `assess_flow`.
- **Finding 8.** The `AuthenticCadence` fallback was dead, since no cadence is possible where the voices never sound apart, and is removed. `AvoidOverlappingVoices#wrong_sides` is live and now pinned: two crossed sonorities draw no overlap.
- **Finding 9, fixed.** The comments say "companion", and the symmetry spec names the guidelines it covers.

## Learnings

### What went well

- Running every harmony guide from both voices over the inventions sorted the guidelines into symmetric, asymmetric, and one-sided before any design depended on the sorting.
- Rob's rule that a moved grade must be defended, not prevented, paid off: the five new marks on the constructed triple-meter example were real parallel fifths, and the example was the thing to fix.

### What was surprising

- "Texture-level" turned out to be two scopes. A pair rule can run once per pair, but the length of a flow and a halt of all the voices are judged once for the flow.
- A pairwise reader that walked the attacks of every voice multiplied a pair's marks when a faster third voice was added. The corpus has no three-voice flow, and the three-voice specs used only whole notes.
- A slow guideline in the species core stalls every agent's spec run, not only its author's.

### What to do differently

- In a three-voice spec, give the third voice a different rhythm and compare the pair's marks with and without it.
- A spec that must catch an unclassified guideline has to find guidelines from the source; pinning the declared lists does not.
