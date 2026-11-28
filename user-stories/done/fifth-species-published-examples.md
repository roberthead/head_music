<!--
metadata:
  created_at:   2026-11-15T21:09:48-05:00
  activated_at: 2026-11-28T10:48:17-08:00
  planned_at:   2026-11-28T11:15:00-08:00
  finished_at:  2026-11-28T13:57:22-08:00
  updated_at:   2026-11-28T13:57:22-08:00
-->

# Story: Fifth Species Grades Published Examples Highly

## Summary

AS a consumer of the gem grading fifth-species and free-species counterpoint
I WANT the correct published examples, in Fux and elsewhere, to score highly under the fifth species melody and harmony guides
SO THAT a student who writes the way the textbooks do isn't marked down for it

## Acceptance Criteria

- Every correct published fifth-species example in the fixtures scores highly under `fifth_species_melody` and `fifth_species_harmony`, graded on the counterpoint voice. High, not necessarily perfect: a mark that a source shows to be the author's liberty may stay
- The corpus holds fifth-species examples from beyond Fux: at least Salzer & Schachter, and others where a transcription is available (Clendinning, Davis and Lybbert, Kennan). Jeppesen is left out: he describes Palestrina's tradition, and his fifth-species examples belong to [sixteenth-century-style](../backlog/sixteenth-century-style.md)
- Each mark on a published example is investigated and settled one of three ways, with its source. A mark an earlier story settled keeps its verdict and is cited, not reopened: `StepOutOfUnison`, `ConsonantClimax`, `AlwaysMove`, and `PreferLongBeforeShort` on Fux's lines, in [fifth-species-guide-improvements](../done/fifth-species-guide-improvements.md), and figure 85b's `EmbellishedSuspensionTreatment`, in [grade-every-fux-fifth-species-figure](../done/grade-every-fux-fifth-species-figure.md)
  - the guideline is over-applied, and it is changed, citing a non-Fux source for the rule as changed
  - the fixture is wrong (an octave or pitch error in the transcription), and it is fixed against the scan or the edition
  - the author takes a liberty, and the mark is pinned and the example excluded by name with the reason, on the pattern of `guide_species_diagonal_spec.rb`'s liberties
- A spec pins the floor: the lowest grade the correct examples reach under each guide, with named exclusions, never by loosening the comparison. "Highly" means the floor is at least 0.95 on each guide. An example still below 0.95 once its marks are settled is excluded by name with its liberty
- Grade changes to other species are reported, and each is justified or avoided
- Each changed guideline's instruction and violation sentence still describes the rule it now applies, in every locale that carries the sentence
- CHANGELOG entry under Unreleased for any changed guideline

## Notes

Found while reviewing the plan for [free-species-guide](../done/free-species-guide.md) (2026-11-15). Free species inherits the fifth-species craft, so anything fixed here improves free species grading too. Free species can start first: its corpus spec asserts only its own new guidelines.

### Marks on Fux's counterpoint voices (2026-11-28, at 58765e0e)

Graded under `fifth_species_melody` and `fifth_species_harmony`. This replaces the first read of 2026-11-15; the cause of each unsettled mark is in the Implementation Plan.

| Guideline | Figures | Status |
|---|---|---|
| `ApproachPerfectionContrarily` | 82, 85b, 86a (twice), 86b | Unsettled |
| `PreferContraryMotion` | 82 | Unsettled |
| `NoParallelPerfectOnDownbeats` | 85b, 86a | Unsettled |
| `NoParallelPerfectAcrossBarline` | 86a | Unsettled |
| `AvoidOverlappingVoices` | 84a (three), 85a | Unsettled |
| `AvoidCrossingVoices` | 82 (twice), 84a | Unsettled |
| `StartOnPerfectConsonance` | 82 | Unsettled |
| `StepOutOfUnison` | 82 (twice), 84a, 85a, 86a | Settled earlier: Fux's liberty |
| `ConsonantClimax` | 84a, 87 upper | Settled earlier: Fux's liberty |
| `AlwaysMove` | 85b | Settled earlier: Fux's liberty |
| `PreferLongBeforeShort` | 88a | Settled earlier: Fux's own N.B. |
| `EmbellishedSuspensionTreatment` | 85b | Settled earlier: Fux's liberty, named in `guide_species_diagonal_spec.rb` |

The free species guide has since landed and moved downbeats onto the meter, which the downbeat rules above read.

Every row marked Unsettled here is settled in the Result section below.

### Principle

Fux is evidence, not an oracle. A mark on a Fux line is a finding to investigate. Changing a rule needs a non-Fux source; otherwise the mark is pinned and the example excluded by name.

### Sources

- `references/fifth-species-counterpoint.md`: cross-source comparison of florid practice
- Salzer & Schachter, *Counterpoint in Composition* (scan on disk): fifth species, pp. 101ff.

## Result (2026-11-28, measured at 2ee7013d)

The corpus holds 22 correct fifth-species lines by three authors: Fux's twelve figures, the eight exercises of Salzer and Schachter's Example 5-21 (two of them Mozart's), and the two counterpoints of Schenker's own exercise. Under `fifth_species_melody` every line grades at 0.9588 or above; the floor is 0.95. Under `fifth_species_harmony` every line but one grades at 0.9708 or above; the floor is 0.97, and Fux's figure 85b is excluded by name at 0.8820. `spec/head_music/style/guide_fifth_species_published_examples_spec.rb` holds both floors, the exclusion, and every mark listed below.

### Rule changes

Nine guidelines or helpers changed, each in its own commit with its source. Seven instruction sentences were reworded to match. Pages were confirmed on the scan; four in the plan were one page off (the accented-fifth passage is p. 106, triple meter p. 77, the fourth-species unison p. 85, the unrepeated climax p. 43).

| Change | Reaches | Source | Commit |
|---|---|---|---|
| Motion into a downbeat is read from the sonority just before it | `ApproachPerfectionContrarily`, `PreferContraryMotion` | S&S pp. 84–85 | 84356165 |
| Accented fifths and octaves are judged by what separates them | `NoParallelPerfectOnDownbeats` | S&S pp. 41, 64–65, 77, 84, 106 | 7599860e |
| Weak beat to downbeat is judged by the tones between | `NoParallelPerfectAcrossBarline` | S&S p. 64 and Example 3-30; p. 84 for the held downbeat | a262834f |
| Overlap is measured against the tone the other voice has just left | `AvoidOverlappingVoices` | S&S p. 19 | 793c1e99 |
| Which voice is lower is read from where the voices mostly sit | `VoiceContext`, and so `StartOnPerfectConsonance` | S&S p. 42 | 905eba32 |
| A downbeat unison held over the bar line is accepted | `NoStrongBeatUnisons` | S&S pp. 85, 106 | ddd81b0f |
| Two intervals that share a held tone are not parallel | `NoParallelPerfect` and its three subclasses | S&S p. 84 | a94adcb9 |
| The leading tone decorated at the cadence is accepted | `Diatonic` | S&S p. 107 | 3f22b748 |
| A lower counterpoint may take its low point as the climax | `ConsonantClimax` | S&S pp. 5, 20 | 86c3dd56 |

The last four were not in the plan. Each surfaced as a mark on Salzer and Schachter's own lines and is settled by their text, which is the criterion's first way.

### Marks on published examples

Every mark the two guides leave on the 22 lines: 28 rows, of which 19 are settled and 9 are pinned but not settled by the criterion's three ways. "Earlier" means the verdict was settled in [fifth-species-guide-improvements](../done/fifth-species-guide-improvements.md) or [grade-every-fux-fifth-species-figure](../done/grade-every-fux-fifth-species-figure.md) and is cited, not reopened. Lines not listed carry no mark: Fux's 83, 84b, 86b, 87a, and 88b, and Example 5-21d.

| Example | Bar:beat | Guideline | What the line does | Settled |
|---|---|---|---|---|
| Fux 82 | 3:3, 4:2 | `StepOutOfUnison` | interior unisons left by leap | Earlier: Fux's liberty (S&S p. 106) |
| Fux 82 | 2:1 (twice) | `AvoidCrossingVoices` | D4 and E4 under the cantus's F4 | Fux's liberty (S&S p. 19); re-read on the scan for the plan |
| Fux 84a | 1:3, 8:3, 10:1 | `ConsonantClimax` | the phrygian line opens and closes on its peak | Earlier: Fux's liberty |
| Fux 84a | 8:2 | `StepOutOfUnison` | an interior unison left by leap | Earlier: Fux's liberty |
| Fux 84a | 6:1 | `AvoidCrossingVoices` | F4 under the cantus's peak A4 | Fux's liberty (S&S p. 19) |
| Fux 85a | 3:2 | `StepOutOfUnison` | an interior unison left by leap | Earlier: Fux's liberty |
| Fux 85b | 9:3 | `AlwaysMove` | a half note repeated across the bar line | Earlier: Fux's liberty |
| Fux 85b | 1:3 | `EmbellishedSuspensionTreatment` | a suspension whose resolution has moved on by beat 3 | Earlier: Fux's liberty; excluded from the harmony floor by name |
| Fux 86a | 8:2 | `StepOutOfUnison` | an interior unison left by leap | Earlier: Fux's liberty |
| Fux 87 upper | 7:1, 7:3 | `ConsonantClimax` | the peak re-approached by leap within one bar | Earlier: Fux's liberty |
| Fux 88a | 5:1 | `PreferLongBeforeShort` | quarters before a half | Earlier: Fux's own N.B. |
| S&S 5-21a | 3:3, 5:2 | `ConsonantClimax` | the peak E5 returns as the upper neighbor of the next suspension | Authors' liberty against their own "the climax itself should not be repeated" (p. 43) |
| S&S 5-21b | 4:1 | `AvoidOverlappingVoices` | both voices rise out of the unison on the fourth quarter of bar 3 | Authors' liberty against their own definition (p. 19; pp. 19–20 on the unison) |
| S&S 5-21c | 5:3 | `ConsonantClimax` | the peak F5 is the seventh step, held as a suspension | Not settled: pinned. S&S bar only the leading tone as a high point (p. 8); the gem asks for consonance with the tonic. See the open questions |
| S&S 5-21c | 5:1, 7:1 | `LimitOctaveLeaps` | two octave leaps | Not settled: pinned. See the open questions |
| S&S 5-21c | 6:3 | `PrepareOctaveLeaps` | an octave leap that continues a step down | Not settled: pinned. See the open questions |
| S&S 5-21e | 3:3, 9:1 | `ConsonantClimax` | the phrygian line closes on its peak, as Fux's 84a does | Authors' liberty (p. 43) |
| S&S 5-21e | 2:4 | `PrepareOctaveLeaps` | an octave leap that continues a step up | Not settled: pinned. See the open questions |
| S&S 5-21f | 2:1, 5:1, 7:1 | `LimitOctaveLeaps` | three octave leaps | Not settled: pinned. See the open questions |
| S&S 5-21f | 2:1, 5:3, 7:2 | `SingableRange` | an eleventh, B2 to E4 | Authors' liberty against their own tenth (p. 4) |
| S&S 5-21f | 4:3, 6:4 | `PrepareOctaveLeaps` | two octave leaps that continue a step | Not settled: pinned. See the open questions |
| Mozart 5-21g | 2:3, 3:3 | `StepOutOfUnison` | two unisons off the beat left by leap | Mozart's liberty (S&S p. 106) |
| Mozart 5-21g | 7:1 | `AvoidCrossingVoices` | F4 under the cantus's peak A4 | Mozart's liberty (S&S p. 19) |
| Mozart 5-21h | 5:2 | `SingableIntervals` | a major sixth up, G3 to E4 | Not settled: pinned. See the open questions |
| Schenker upper | 7:1 | `AvoidCrossingVoices` | F4 under the cantus's peak A4, the same bar as Mozart's | Schenker's liberty (S&S p. 19) |
| Schenker upper | 5:1 | `NoParallelPerfectAcrossBarline` | a fifth leapt into on beat 2 of bar 5, two quarters before the fifth on the next downbeat | Schenker's liberty; S&S's Example 3-30 marks the shape "poor" (p. 64) |
| Schenker lower | 4:3, 6:4 | `Diatonic` | B flat as the upper neighbor of A, and B flat rising to C against the cantus's F | Not settled: pinned. S&S give the flat "in general" to descent (p. 10). See the open questions |
| Schenker lower | 3:2 | `SingableIntervals` | a minor sixth down, C4 to E3 | Not settled: pinned. See the open questions |

No fixture was found wrong. The eight S&S lines were read from the scan at 600 dpi, the doubtful notes re-read on enlargements, and Mozart's two reproduce every printed interval figure apart from the three errors the Preface names (p. ix). Schenker's two were read from the archive.org scan of the first edition and have no second encoding.

### Corpus movement

Baseline `58765e0e`, final `2ee7013d`. Of the 5808 rows the corpus held before, 376 moved: 296 rose and 80 fell. 660 rows are new (20 voices of the two new sources, 33 guides each).

Fifth species, Fux's lines on their own guides:

| Figure | melody before | melody after | harmony before | harmony after |
|---|---|---|---|---|
| 82 | 0.9717 | 0.9825 | 0.9434 | 0.9764 |
| 84a | 0.9676 | 0.9676 | 0.9562 | 0.9854 |
| 85a | 0.9892 | 0.9892 | 0.9854 | 1.0000 |
| 85b | 0.9892 | 0.9892 | 0.8528 | 0.8820 |
| 86a | 0.9892 | 0.9892 | 0.9472 | 1.0000 |
| 86b | 1.0000 | 1.0000 | 0.9854 | 1.0000 |

These match the plan's prototype to four places. The other six figures did not move.

Other species, each on its own harmony guide, counterpoint voice:

| Line | Before | After | Why |
|---|---|---|---|
| Fux figure 33, second species | 0.9705 | 1.0000 | Motion: a perfect consonance its downbeats approached in similar motion is reached from the weak half by contrary motion |
| Fux figure 55, third species | 0.9413 | 0.9738 | Motion, and accented fifths four quarters apart, which S&S permit in third species (p. 64) |
| Fux figure 73, fourth species | 0.9783 | 1.0000 | Motion: its syncopations are oblique |
| Fux figure 14, first species | 0.8695 | 0.9348 | Overlap: its lower counterpoint crosses the cantus for four bars, which were marked as crossings and again as overlaps |
| Constructed triple-meter line | 0.8294 | 0.8243 | Motion tightens: the fifths in bars 2 and 8 are reached in direct motion from the third quarter. A constructed line, not a published one |

Rows that fell, all justified:

- **32 rows, the two voices of the constructed triple-meter line**, by at most 0.0082, for the reason above.
- **16 rows, the cantus firmus voice of Fux's first-species figure 21**, by at most 0.0292. Its counterpoint opens on a unison and both voices rise, an overlap that was already marked on the counterpoint. The old comparison never marked a voice's first note; the new one marks both voices.
- **32 rows, the two synthetic ladders set against a cantus firmus**, by at most 0.0472. They double the cantus for three bars and share its extremes, so the old placement test put them neither above nor below it and overlap was never examined.

The hand-built line in `second_species_harmony_spec.rb` falls from 0.6979 to 0.6797: its two parallel fifths from the weak half into a downbeat are now also direct approaches to a perfect consonance. Cantus firmus voices graded against a florid partner moved with their counterpoints and are pinned in the snapshot, not asserted.

### Departures from the plan

- **First-species rows move.** The plan asked that the overlap change match today's first-species verdicts if the prototype's movement there came from a unison or a crossing. It came from both, and the two wishes conflict: the crossing double-count cannot stay in first species and go in fifth, where the plan's own table removes it from figures 82 and 84a. The text was followed (S&S p. 19, "without crossing parts"), and the two movements are reported above.
- **A third downbeat in a row is not always marked.** The plan marked it "whatever separates them". S&S allow it in a syncopated chain of fifths and sixths reached by step (p. 84), so that chain is exempt.
- **A downbeat fifth held over the bar line is not paired with a weak-beat fifth.** The plan's weak-beat rule counted tones only. Mozart's bars 4 and 5 in Example 5-21g showed the case: the second fifth is an octave held over, which is oblique motion (p. 84).
- **Four more rule changes**, listed above, because the new lines carried marks the plan could not have seen.
- **The floor spec sits at `spec/head_music/style/guide_fifth_species_published_examples_spec.rb`**, beside the diagonal spec, because RuboCop requires the path to match the described class. It also lists every remaining mark, so liberties are pinned in one table as well as in the guideline specs the plan named.

### Other authors

Salzer and Schachter satisfy the criterion's "at least". One bounded search (2026-11-28) looked for a complete two-voice fifth-species example by another author that can be read in full:

- **Added: Schenker, *Kontrapunkt* I (1910), Example 514 no. 10, p. 443**, "Kp. H. Sch. (über den C. f. von Fux)". Open scan at archive.org, item `kontrapunkt21sche`. The same Aufgaben reprint exercises by Albrechtsberger and Cherubini (pp. 440–442), which were not transcribed.
- **Not available:** Schoenberg's *Preliminary Exercises*, Davis and Lybbert, and Kennan are borrow-only at archive.org. Clendinning and Marvin were not found there. Open Music Theory's fifth-species chapter embeds only Fux's exercises and a suspension chain.
- **Found and left out:** Bellermann's *Der Contrapunkt* (1901, pp. 187–191) prints fifth-species examples "größtenteils aus Fux", unattributed one by one and in old C clefs. Bellermann teaches Palestrina's style, so they belong with Jeppesen in [sixteenth-century-style](../backlog/sixteenth-century-style.md).

### Open questions

Nine marks, on five questions, stay on published lines where Salzer and Schachter's text is more permissive than the rule the gem holds. By the criterion's own test that is evidence of over-application, and the criterion would have each rule changed. They were pinned and not changed because each rule comes from Fux or from general melodic teaching, not from a misreading of florid rhythm, and loosening it would regrade every species. That is a decision about which pedagogy the shared guides follow, so each is Rob's call.

Rob decided all five on 2026-11-28: every rule stays as it is. The nine marks are recorded liberties, which settles criterion 3.

- **Sixths.** S&S list "major and minor sixths" among the usable melodic intervals, with no direction (p. 4). `SingableIntervals` allows only the ascending minor sixth, as Fux does. Mozart leaps a major sixth up and Schenker a minor sixth down. **Decided:** the sixths stay as they are.
- **How many octave leaps.** "It is neither necessary nor desirable to lay down precise rules as to the number of large leaps that can safely occur within an exercise" (p. 65). `LimitOctaveLeaps` allows one. Example 5-21c has two and 5-21f three. The guideline is weak. **Decided:** the limit stays at one.
- **Entering an octave leap.** "After two or three conjunct tones, it is possible to leap in the same direction without bad effect" (p. 65). `PrepareOctaveLeaps` asks that the octave be entered from within its span. Examples 5-21c, e, and f each continue one step into the leap. The guideline is weak. **Decided:** it stays marked.
- **Dorian B flat.** S&S give the flat "in general" to descent (p. 10). `Diatonic` exempts it only when approached from above and left downward. Schenker uses it as the upper neighbor of A, and rising to C where B natural would make a tritone with the cantus. **Decided:** the flat stays accepted as Salzer and Schachter give it, in descent, and no further.
- **What may be a high point.** S&S bar the leading tone, and "the raised seventh step in minor", as a climax (p. 8). `ConsonantClimax` asks that the peak be consonant with the tonic, which also bars the natural seventh that Example 5-21c peaks on. No source in `references/` states the wider rule. **Decided:** the peak stays consonant with the tonic; of the 109 published voices in the corpus, two peak on a tone that is not.

Two gaps were found and are not marks on any published line:

- `NoParallelPerfectWithSyncopation` does not apply the fourth-species rule its name promises: fifths or octaves in consecutive measures "separated by a dissonant suspension" are unacceptable (8 9-8, 5 4-5; S&S p. 84). After this story, in a counterpoint set against a whole-note cantus firmus, it marks only what `NoParallelPerfectAcrossBarline` also marks.
- `SalzerSchachterCantusFirmus` uses the same interval whitelist as the Fux guide, though S&S allow both sixths (p. 4).

## Review

Reviewed 2026-11-28 by a fresh agent at `19d3808e`; findings resolved through `6e2a9d09`.

### Acceptance criteria

| # | Criterion | Verdict | Evidence |
|---|---|---|---|
| 1 | Published examples score highly | ✅ | `spec/head_music/style/guide_fifth_species_published_examples_spec.rb:19`, one example per line. The reviewer's regrade gave 22 lines, melody minimum 0.9588, harmony minimum 0.9708, figure 85b at 0.8820 |
| 2 | Examples beyond Fux | ✅ | `spec/spec_helper.rb` (`SALZER_SCHACHTER_FIFTH_SPECIES_EXAMPLES`, `SCHENKER_FIFTH_SPECIES_EXAMPLES`), `spec/support/guide_grading.rb:23`. The archive.org availability of the other authors was not re-checked |
| 3 | Each mark settled one of three ways | ⚠️ | Every mark is pinned by name and position. Nine of the 28 are not settled: where S&S's text is more permissive than the rule, the rule was kept and the question left to Rob (see the open questions) |
| 4 | Floor spec with named exclusions | ✅ | Same spec: the floors, the 0.95 minimum, the floor equal to the lowest grade rounded down, the exclusion present and below 0.95 |
| 5 | Other-species changes reported and justified | ✅ | The reviewer's own base-to-head regrade reproduced 376 moved, 296 rose, 80 fell, 660 new, and the three classes of falls |
| 6 | Sentences describe the rule now applied | ✅ | Partial at review: two unchanged sentences no longer fitted. Both reworded in `6e2a9d09`; seven sentences now match their rules in `lib/head_music/locales/en.yml`, the only locale with these keys |
| 7 | CHANGELOG under Unreleased | ✅ | One entry per changed guideline. Every row count and grade matched the snapshot at its commit, apart from one wording slip since corrected |

### Findings

Each was reproduced before it was fixed. None moved a corpus row; a regrade after the fixes is byte-identical to the pinned snapshot.

1. **A third voice separated parallels between the other two.** The two parallel guidelines counted every attack in the flow as a tone between two perfect intervals. Fixed in `fb9d84e5`: they count the voice's and its cantus firmus's attacks.
2. **Overlap read across the other voice's rest to a stale tone.** The walk paired only moments both voices sounded, so a voice returning below the tone the other had just left was marked for the tone it held a bar earlier. Fixed in `5cf3c416`: each voice keeps the tone it last sounded.
3. **Any accompanied voice with nothing below it counted as a lower counterpoint.** A line beside a silent voice or its own double passed `ConsonantClimax` by its low point. Fixed in `3a51cb57`: a voice must sit above it.
4. **The decorated leading tone accepted any step neighbor**, an augmented second among them. Fixed in `2f48b8d8`: a major or minor second.
5. **The third-downbeat exemption did not ask for a chain of fifths and sixths**, only for a held tone reached by step, so three octaves passed. Fixed in `e47e56e6`: a fifth whose held tone was struck as a sixth.
6. **Wording.** Two stale sentences, a spec comment that still spoke of downbeat-to-downbeat motion, a spec name that promised more than it asserted, a changelog line that listed figure 82's counterpoint a commit early, and a claim in this story about `NoParallelPerfectWithSyncopation` that held only against a whole-note cantus firmus. Fixed in `5cf3c416` and `6e2a9d09`, and above.

Confirmed clean by the reviewer: lint, degenerate inputs (empty and one-note voices, a voice resting through a downbeat, voices crossed throughout, 3/4, a florid cantus firmus), every page citation and quotation, and the transcriptions it read against the scans (Examples 5-21a, b, c in part, f, g, and both of Schenker's lines; d and h were not checked, e only skimmed).

## Learnings

What went well:

- **Fixtures before rule changes.** Adding Salzer and Schachter's eight lines first meant each rule change was measured on two authors, and it surfaced four over-applications the plan could not see, because the plan was measured on Fux alone. A plan built on one author's lines should expect the next author's to add findings.
- **The prototype table held.** Fux's grades after the five planned changes matched the plan's prototype to four places, and the reviewer's own commit-by-commit regrade matched every changelog count. One capture per commit made both checks cheap.
- **Printed interval figures are a second encoding.** Mozart's two exercises carry figures under the staff, and the Preface lists their three errors, so the transcription could be checked against something other than a second reading.

What was surprising:

- **The OCR puts running heads between a page's two columns**, so four page numbers taken from it were one off, and two earlier stories had cited "the climax itself should not be repeated" as p. 42 where it is p. 43. A citation needs the rendered page.
- **The plan contradicted itself on first species.** It asked that the overlap change move nothing there and also removed the crossing double-count from figures 82 and 84a, which is the same code. A prototype movement left "to explain before committing" was a decision not yet made.
- **The two-voice corpus cannot show three-voice or rest defects.** All five logic defects the review found were in such cases: `HarmonicContext#positions` spans every voice in the flow, so it must not count the tones between two voices; a walk over shared sonorities goes stale across a rest; and `bass_voice?` is true for a voice beside a silent companion or its own double.
- **`MelodicInterval#step?` is true for an augmented second.** A rule that means a neighbor has to ask for a major or minor second.
- **"Mostly sits" counts attacks, not time.** One bar of four quarters under the cantus firmus outvotes three whole-note bars above it.
- **A source can be more permissive than the rule without the rule being over-applied.** The criterion offered three ways to settle a mark and nine marks fitted none: S&S allow what the Fux-derived rule bars. The line that held up was to follow S&S where the gem's rule is theirs or is a measurement they state more exactly, and to ask Rob where it is Fux's.

What to do differently:

- Probe each new walk with three voices, a rest in each voice, and a silent companion before asking for review.
- When a story's criterion lists the ways a finding may be settled, ask at planning what happens to a finding that fits none.
- Run the long tasks one at a time. `rake validate`, the coverage run, and a reviewing agent together, on a machine also running a game, took over ten minutes each.

## Implementation Plan

Add Salzer and Schachter's eight complete fifth-species exercises (Example 5-21) to the corpus beside Fux's twelve, then settle every unsettled mark. Measured ahead of the plan, the unsettled marks on Fux's lines come from five places where a guideline written for one note against one reads a florid line downbeat to downbeat or by its extreme pitch. Salzer and Schachter state the rule for each, so each is a sourced rule change. What is left is pinned as a liberty, and a new spec holds the floor.

### Measured before planning (2026-11-28, at 58765e0e)

The story's first read of the marks, from 2026-11-15, had gone stale: `fifth-species-guide-improvements` had already settled the melodic preferences, and three stories have landed since. The Notes table now holds today's marks, and this section gives their causes.

Already settled, and the verdicts stand (see "Marks on Fux's lines" in [fifth-species-guide-improvements](../done/fifth-species-guide-improvements.md) and [grade-every-fux-fifth-species-figure](../done/grade-every-fux-fifth-species-figure.md)):

| Guideline | Figures | Verdict |
|---|---|---|
| `StepOutOfUnison` | 82 (twice), 84a, 85a, 86a | Fux's liberty: interior unisons left by leap (S&S p. 106) |
| `ConsonantClimax` | 84a, 87 upper | Fux's liberty: the peak repeated (S&S pp. 8, 42) |
| `AlwaysMove` | 85b | Fux's liberty: a half repeated across the bar line |
| `PreferLongBeforeShort` | 88a | Fux's own N.B. |
| `EmbellishedSuspensionTreatment` | 85b | Fux's liberty, the one primary mark; named in the diagonal spec |

Unsettled, with the cause found by reading each guideline and each bar:

| Guideline | Marks | Cause | Proposed settlement |
|---|---|---|---|
| `ApproachPerfectionContrarily` | 82 bar 5; 85b bar 4; 86a bars 7 and 10; 86b bar 6 | `HarmonicContext#motions` pairs each downbeat with the downbeat before it. In four of the five the counterpoint is tied into the downbeat, so the fifth or octave arrives by oblique motion. In 86a bar 7 the fifth is reached from the fourth quarter by contrary motion | Over-applied. S&S p. 84: "Syncopated rhythm, in two-part texture, produces only oblique motion. Therefore, the problem of 'hidden' fifths and octaves (approaching the perfect interval in similar motion) will arise only when the syncopations are temporarily abandoned" |
| `PreferContraryMotion` | 82 (seven) | The same measure. Fux ties into most of 82's downbeats, and on the next page (Mann p. 65) Aloysius recommends approaching the downbeats by "oblique motion—or syncopations—in most instances" | Over-applied, same source |
| `NoParallelPerfectOnDownbeats` | 85b bars 3 to 4 (octaves); 86a bars 9 to 10 (fifths) | Both second intervals are held over the bar line from a consonance struck on beat 3 | Over-applied. S&S p. 105: accented fifths and octaves "are valid when separated by three quarter notes, as in third species"; p. 84: in consecutive measures "separated by a consonant interval, the effect is altogether different" |
| `NoParallelPerfectAcrossBarline` | 86a bar 6 beat 2 to bar 7 | Every weak-beat interval is paired with the next downbeat, here two fifths with two stepwise quarters between | Over-applied. S&S p. 64: fourth to first quarter excluded, third to first "also incorrect", and "with two intervening tones (second to first beat) take care not to emphasize the intervals through a leap" |
| `AvoidOverlappingVoices` | 84a 5:4, 6:1, 8:2; 85a 7:1 | A note is compared with the cantus's next note whatever the line does in between. In 85a the counterpoint has left A3 for A4 before the cantus reaches C4. 84a 5:4 and 6:1 are the bar-6 crossing counted again | Over-applied. S&S p. 19: "If, without crossing parts, the lower voice moves to a tone higher than the preceding tone of the upper voice" |
| `StartOnPerfectConsonance` | 82 | `bass_voice?` asks whether any other voice reaches lower. 82's D4 in bar 2 equals the cantus's lowest pitch, so the upper counterpoint is read as the bass and its opening A as off the tonic | Over-applied. S&S p. 42: "the initial tone remains an octave or fifth from the cantus in the upper counterpoint, a unison or octave in the lower" |
| `AvoidCrossingVoices` | 82 bar 2 (D4 and E4 under F4); 84a bar 6 (F4 under the cantus's A4) | Printed so. 82 bar 2 was re-read on the scan for this plan; 84a matched the kern in the earlier story | Fux's liberty. S&S p. 19: "it is best at this stage to exclude crossings and leave the relative positions of the voices constant". Pinned |

A throwaway prototype of the five rule changes (scratch only, nothing committed) graded the whole corpus before and after:

| Figure | melody now | melody after | harmony now | harmony after | marks left |
|---|---|---|---|---|---|
| 82 | 0.9717 | 0.9825 | 0.9434 | 0.9764 | `StepOutOfUnison`, `AvoidCrossingVoices` |
| 83 | 1.0000 | 1.0000 | 1.0000 | 1.0000 | none |
| 84a | 0.9676 | 0.9676 | 0.9562 | 0.9854 | `ConsonantClimax`, `StepOutOfUnison`, `AvoidCrossingVoices` |
| 84b | 1.0000 | 1.0000 | 1.0000 | 1.0000 | none |
| 85a | 0.9892 | 0.9892 | 0.9854 | 1.0000 | `StepOutOfUnison` |
| 85b | 0.9892 | 0.9892 | 0.8528 | 0.8820 | `AlwaysMove`, `EmbellishedSuspensionTreatment` |
| 86a | 0.9892 | 0.9892 | 0.9472 | 1.0000 | `StepOutOfUnison` |
| 86b | 1.0000 | 1.0000 | 0.9854 | 1.0000 | none |
| 87 upper | 0.9825 | 0.9825 | 1.0000 | 1.0000 | `ConsonantClimax` |
| 87a | 1.0000 | 1.0000 | 1.0000 | 1.0000 | none |
| 88a | 0.9946 | 0.9946 | 1.0000 | 1.0000 | `PreferLongBeforeShort` |
| 88b | 1.0000 | 1.0000 | 1.0000 | 1.0000 | none |

On Fux alone the floor would be 0.9676 on the melody guide (84a) and 0.9764 on the harmony guide (82), with 85b excluded by name at 0.8820.

Movement elsewhere in the prototype: 344 of 5808 rows changed fitness, all under species harmony guides and their composites, plus figure 82 under the eight melody guides. On their own guides, figure 33 rose from 0.9705 to 1.0000 on `second_species_harmony` and figure 73 from 0.9783 to 1.0000 on `fourth_species_harmony` (both from the motion change), and figure 55 from 0.9413 to 0.9738 on `third_species_harmony` (accented fifths, which S&S p. 64 permits in third species, and overlap). Two movements need explaining before their change lands: two Fux first-species counterpoints rose under the overlap change (0.8695 to 0.9348 and 0.9708 to 1.0000 on `first_species_harmony`), and the constructed triple-meter line fell by 0.005 under the motion change.

### Steps

Capture `bin/guide_grade_corpus.rb` output before the first edit and after every step, and join each pair with `bin/guide_grade_table.rb`. One cause per commit. Record the measuring commit beside every number that enters the story.

1. **Transcribe Salzer and Schachter's Example 5-21 a to h.** Fixtures first, so the rule changes are measured on both authors and no fixture drops out of a join.
   - Scan: `~/Documents/_music-study/counterpoint/Salzer-Schachter.pdf`, PDF pages 125 and 126 (printed 108 and 109). Image only, so render at 600 dpi and crop one system at a time. Read each line twice: pitches, then ties and accidentals. The cantus is in alto clef; b, d, f, and h set the counterpoint below it in bass clef.
   - `spec/spec_helper.rb`: `SALZER_SCHACHTER_FIFTH_SPECIES_EXAMPLES` and `salzer_schachter_fifth_species_examples`, built with `species_examples`, each entry giving `key:`, `cantus_firmus:`, and `counterpoint:`. Sources read "Salzer and Schachter Example 5-21a" through "5-21h"; g and h add "(Mozart, from the Attwood studies)", as the book attributes them.
   - Checks in place of a second encoding: g and h print interval figures under the staff, which the transcription must reproduce apart from the errors the Preface names (p. ix); g is a variation of Fux's figure 82 and can be laid against it; and grading is a transcription check, since an octave slip shows at once as crossing marks.
   - `spec/support/guide_grading.rb`: add the accessor to `PUBLISHED_SOURCES`. Regenerate the snapshot: 528 rows added (8 examples, 2 voices, 33 guides), none moved.
   - Other authors: Clendinning, Davis and Lybbert, Schoenberg's *Preliminary Exercises*, and Kennan are not on disk (`mdfind`, 2026-11-28; the Kennan folder holds only Finale exercises). Spend one bounded search on archive.org full texts and Open Music Theory for a complete two-voice fifth-species example in the species tradition. Add what can be read in full; record what was looked for and not found. Salzer and Schachter satisfy the criterion's "at least".
   - Commit: fixtures and snapshot.

2. **Grade the new lines and settle their marks.** List every mark on the eight counterpoints under `fifth_species_melody` and `fifth_species_harmony`. Re-read the scan for each mark first. A mark that survives is over-applied (and joins step 3 with its S&S page) or the author's liberty (and is pinned in step 5). A rule the authors break in their own model exercise is strong evidence of over-application, since the book states the rules these guides descend from, but the test is still the text.

3. **The five rule changes**, each in its own commit with its specs, its snapshot movement explained by class, and its CHANGELOG line written from the captured diff. Each negative example breaks one clause, checked by deleting the clause.
   1. **Motion into a downbeat is read from the sonority just before it.** `lib/head_music/style/guideline/harmonic_context.rb`, `motions`: pair each downbeat interval with the interval at the last attack in either voice before it. A note tied over the bar line is then oblique motion, and first species is unchanged by construction; assert that no first-species row moves. Reaches `ApproachPerfectionContrarily` and `PreferContraryMotion`. Specs in `approach_perfection_contrarily_spec.rb` and `prefer_contrary_motion_spec.rb`: a fifth tied into is not marked; a fifth reached in similar motion from the fourth quarter is marked even where the two downbeats move contrarily, which today passes; figure 86a bars 6 to 7 by name. Explain the triple-meter line's 0.005 fall before committing.
   2. **Accented fifths and octaves are judged by what separates them.** `no_parallel_perfect_on_downbeats.rb`: a same-size perfect interval on the next downbeat is marked unless it is held over the bar line, or two or more notes are struck in the second half of the bar between them. That marks one note against one (S&S p. 16) and two halves (p. 41), allows four quarters (p. 64), half-quarter-quarter (p. 105), and a consonant syncopation (p. 84), and still marks three quarters in 3/4, where "rules governing octaves and fifths will follow the procedures of second species" (p. 76). A third consecutive downbeat with the same perfect interval is marked whatever separates them: "No more than two consecutive downbeats should contain the same perfect interval" (p. 64).
   3. **Weak beat to downbeat is judged by the tones between.** `no_parallel_perfect_across_barline.rb`: marked with none or one between; with two, marked only when either perfect interval is leapt into; with more, not marked (S&S p. 64).
   4. **Overlap is measured against the tone the other voice has just left.** `avoid_overlapping_voices.rb`: walk adjacent sonorities; a voice overlaps when it moves past the other voice's tone in the sonority before, and the voices are not crossed (S&S p. 19). Explain the two first-species movements before committing: if they come from how the prototype treats a unison or a crossing, match today's first-species verdicts and move nothing there.
   5. **Which voice is lower is read from where the voices mostly sit.** `lib/head_music/style/guideline/voice_context.rb`, `unsorted_lower_voices` and `unsorted_higher_voices`: compare the two voices at every shared attack, as `AvoidCrossingVoices#predominant_pitch_orientation` does, falling back to the extremes when they never sound together. Reaches `bass_voice?`, and so `StartOnPerfectConsonance`, and the overlap rule. Lands after the overlap change: alone it lowered figures 82 and 55 by feeding the old overlap comparison.

4. **Strings.** The instruction for `no_parallel_perfect_on_downbeats` says "every downbeat fifth or octave" and the one for `no_parallel_perfect_across_barline` says "a fifth or octave on a weak beat"; neither will be true. Reword instruction and violation in `lib/head_music/locales/en.yml`, the only locale that carries these keys, and regenerate `spec/fixtures/style/english_strings.yml`.

5. **Pin the liberties and the floor.**
   - `spec/head_music/style/guides/fifth_species_published_examples_spec.rb`, on the pattern of `guide_species_diagonal_spec.rb`: parse the fixtures once; for `fifth_species_melody` and `fifth_species_harmony`, every correct example's counterpoint grades at or above that guide's floor; a map from guide key to source to reason names the exclusions; each named exclusion is asserted present and below the floor, so a stale one fails; the corpus is asserted to hold at least two authors.
   - The floor for each guide is the lowest grade its unexcluded examples reach, rounded down to two places, set from the committed fixtures after step 3, and at least 0.95. An example still below 0.95 with its marks settled is excluded by name.
   - `avoid_crossing_voices_spec.rb`: contexts pinning figure 82 bar 2 and figure 84a bar 6 as recorded verdicts, as `consonant_climax_spec.rb` does for its liberties. The same for any liberty step 2 finds.
   - `free_species_harmony_corpus_spec.rb`: its comment says the inherited craft marks Fux's lines and points here; rewrite it to what is true afterward.

6. **Record.**
   - This story: a "Marks on published examples" table (example, bar and beat, guideline, notes, how settled, source and page), and the snapshot movement by class with other species listed row by row and justified.
   - The page numbers in this plan come from the OCR's running heads and the book's index. Confirm each on the scan before it is quoted in the reference or the CHANGELOG.
   - `references/fifth-species-counterpoint.md` sections 3.9 to 3.12: replace "S&S (via WKMT)" with the book's own words and pages, and add "In head_music" notes for the five rules. Check `references/second-species-counterpoint.md`, `third-species-counterpoint.md`, and `fourth-species-counterpoint.md` for statements the changes make false.
   - `CHANGELOG.md` under Unreleased, Changed: one entry per guideline, each naming the grades that rise and any that fall.

7. **Validate.** `bundle exec rubocop -a`, then `bundle exec rake validate` judged by its exit status, then `bundle exec rake` once for coverage.

### Data model changes

None. No guide gains or loses an item, so item counts and tier weights hold.

### Tests

- Guideline specs for each of the five changes, with a positive and a one-clause negative example for every exemption, and the Fux bars that prompted each named in a context.
- `fifth_species_published_examples_spec.rb`: the floor, the named exclusions, and the two-author check.
- `avoid_crossing_voices_spec.rb`: the two pinned liberties.
- The corpus snapshot, regenerated once per commit and read row by row for the moved rows.
- No stdout assertions.

### Risks and open questions

- **Triple meter.** The second-half test marks accented fifths in 3/4 third species because S&S p. 76 sends triple meter to second-species procedure, though they add that such fifths "may occasionally occur". Counting intervening tones alone would allow them. Recommendation: follow the page as written.
- **Emphasis is not modelled for accented fifths.** S&S allow them "except where the perfect intervals receive unusual melodic emphasis" (p. 105) and warn against large leaps and sequence (p. 64). Only the leap clause of the weak-beat rule is implemented. A line that leaps into both accented fifths will pass.
- **The motion change also tightens.** A perfect consonance approached in similar motion from the last note of the bar is newly marked where the downbeats happened to move contrarily. That is the rule as every source states it, and some row may fall for it; the triple-meter line is the one seen so far.
- **Transcription from an image-only scan has no second encoding.** The printed figures cover only g and h. A wrong note that happens to be consonant and stepwise will not show in the grades.
- **The new lines are tonal.** Example 5-21 is in A major, G minor, and C major or D dorian rather than six modes, with the raised sixth and seventh in minor. `Diatonic` already exempts those; anything else it marks is a finding for step 2.
- **Mozart's two.** The book prints them as illustrations and corrects their figuring, not their notes. If either breaks a rule the book states, it is excluded by name like 85b.
- **Cantus rows move.** Every changed guideline also grades the cantus voices against their florid partners. Those rows are pinned, not asserted; their movement is reported as one class.
- **More than two voices.** The placement change reads each other voice against the graded one, as today, but no corpus entry has three voices. A three-voice spec case belongs with the change.
- **Cost of the new walks.** `motions` and the overlap walk look up the attack before each downbeat. Build the list of sonorities once per guideline instance; the prototype's repeated search is quadratic in the number of notes.
