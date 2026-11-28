<!--
metadata:
  created_at:   2026-11-15T21:09:48-05:00
  activated_at: 2026-11-28T10:48:17-08:00
  planned_at:   2026-11-28T11:15:00-08:00
  finished_at:
  updated_at:   2026-11-28T11:23:52-08:00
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

Found while reviewing the plan for [free-species-guide](../current/free-species-guide.md) (2026-11-15). Free species inherits the fifth-species craft, so anything fixed here improves free species grading too. Free species can start first: its corpus spec asserts only its own new guidelines.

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

### Principle

Fux is evidence, not an oracle. A mark on a Fux line is a finding to investigate. Changing a rule needs a non-Fux source; otherwise the mark is pinned and the example excluded by name.

### Sources

- `references/fifth-species-counterpoint.md`: cross-source comparison of florid practice
- Salzer & Schachter, *Counterpoint in Composition* (scan on disk): fifth species, pp. 101ff.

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
