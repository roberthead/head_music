<!--
metadata:
  created_at:   2026-12-07T17:54:29-08:00
  activated_at: 2026-12-08T14:25:53-08:00
  planned_at:   2026-12-08T15:18:14-08:00
  finished_at:  2026-12-09T14:07:49-08:00
  updated_at:   2026-12-09T14:07:49-08:00
-->

# Story: Three-Part First Species Guide

## Summary

AS a counterpoint student writing two voices against a cantus firmus
I WANT a guide that grades three-part first species by the rules Salzer and Schachter teach
SO THAT my exercises are judged as three-voice chords, not as two duets that each happen to include the cantus

## Acceptance Criteria

- A registered guide grades a three-voice first-species exercise with one `assess_flow`, with the cantus in the lowest, middle, or highest voice. The grade is half melody, from the two added voices, and half harmony, from the texture. The cantus voice is never graded.
- **A chord's fault belongs to the texture.** A rule about the chord, such as consonance against the bass, an incomplete chord, doubling, or spacing, is judged once for the flow. Its mark covers the notes at fault: every note of the chord, or the two voices whose spacing is wrong. `guide.assess(voice)` shows a voice the marks that touch its notes.
- **Consonance is judged against the bass.** Each chord must be a major or minor triad in ⁵₃ or ⁶₃ position, a diminished ⁶₃, or an incomplete chord. A fourth between the upper voices draws no mark when the bass supports it (pp. 27, 29), and neither does a tritone between the upper voices of a diminished ⁶₃ (p. 27). The guide marks the root-position diminished triad, the augmented triad and its ⁶₃, the ⁶₄, and any chord that is not a triad, such as Example 1-59 (pp. 27–28).
- **Incomplete chords.** A tripled tone is marked anywhere but the first or last bar. A doubled fifth outside those bars is marked more lightly than a tripled tone, because the book allows it "very occasionally". A doubled sixth is marked in the first or last bar. More than two incomplete chords in a row are marked (pp. 28–29).
- **Unisons and doubling.** A unison is marked anywhere but the first or last bar, and in those bars it may only double the tonic. A doubled leading tone is marked anywhere. An incomplete chord in the first or last bar must double the tonic (pp. 29–30).
- **Spacing.** Outside the first and last bars, outer voices less than a fifth apart are marked. Outer voices more than two octaves apart are marked except at a climax, and upper voices more than an octave apart are marked more lightly (p. 30). A chord whose wide upper spacing is reached by the top voice rising while the middle falls draws no mark, as in Example 1-70; if the spacing persists, the chords after it do.
- **Outer voices.** They are held to the two-part rules: perfect and imperfect consonances in balance, with imperfect ones predominating, and no more than three consecutive intervals of the same kind between any two voices. The balance is marked when at least half of the outer intervals are perfect, counting the first and last bars: the count by which 1-73 fails, with six of eleven. Examples 1-72 (too many tenths) and 1-73 (too many perfect intervals) each draw the mark the text gives them (pp. 31–32).
- **Motion.** Parallel and antiparallel perfect consonances are marked between any two voices. Similar motion into a perfect consonance between the outer voices is marked as in two-part writing. Between an inner and an outer voice it draws no mark when two things hold: the other outer voice moves in contrary direction, and, if the pair is top and middle, the top voice moves by step. The guide pins Examples 1-74 and 1-75 (p. 32).
- **Beginning.** The first chord has the tonic in the lowest voice and doubles no tone but the tonic. The top voice may begin on the third (pp. 32–33, Example 1-77).
- **Last chord.** Like the first, it has the tonic in the lowest voice, holds only the tonic, third, and fifth, and doubles no tone but the tonic. Neither chord is a ⁶₃ or a sixth with doubling (pp. 27, 29, 30).
- **Cadence.** The penultimate chord is complete and consonant (a diminished ⁶₃ counts as consonant) and holds the second degree and the leading tone, raised in minor. Each of those two steps to the tonic. The forms in Examples 1-78 to 1-80 draw no mark, including the bass leaping a fourth or fifth to the tonic and the similar motion into the final octave (pp. 33–34).
- **Cross relation.** In minor, a natural seventh in the bar before the raised seventh is marked, whether it sits in the same voice or in another (p. 34).
- **Added voices are judged as three-part lines.** The melodic guide's ruleset is the one stated for the three-part case:
  - An upper voice may end on the third or fifth: the top voice of 1-83 ends on the fifth, and that of Example 1-79c on the third.
  - The lowest voice may reach the final by a leap of a fourth or fifth.
  - The top voice may begin on the third.
  - A tied repeat, which the book allows twice in an exercise (p. 19), is one note held, not a rhythm fault. A pitch struck again counts as a tie, since the book speaks of "tied (or repeated)" notes, and no tone is held longer than two bars.
- **The book's exercises are a fixture,** following the precedent of `SALZER_SCHACHTER_FIFTH_SPECIES_EXAMPLES` in `spec/spec_helper.rb`.
  - Every mark the guide draws on Examples 1-83 and 1-84a–d is named in the spec with its rule and page. 1-83 draws none from the harmony guide. The book's own exercises break rules the text states, so "no mark" is not asked of them: the plan's measurement lists each, confirmed on the scan.
  - Example 1-84d appears twice: with the Mozart bass the book prints, whose similar motion into the fifth of bar 10 is marked and named, and with Fux's bass from the small notes, which draws no such mark.
- **The order of the voices does not matter.** The same three lines get the same grade and marks in whatever order the flow lists them.
  - Example 1-82 draws the mark for its top voice's three ties (p. 19) and grades below 1-83. It draws none for the sixth with doubling in bar 4 or for the bass's recurring A, which the text gives as gains of the revision and not as rules.
  - Example 1-63a draws its tripled tone in a middle bar, and 1-63b draws none.

## Notes

### What the guides do today

The first probe ran on 2026-12-07 against `main` at `f84c3627`, using the ABC transcription described under Sources. It was run again on 2026-12-08 at `8fa6a728`, after `texture-level-guidelines` landed, with `first_species.assess_flow` and the two added voices named in `voices:`.

- **`first_species` fails the book's own three-part exercises.** Graded flow by flow:

  | Example | Grade | Melody | Harmony |
  |---|---|---|---|
  | 1-73 | 0.728 | 0.715 | 0.740 |
  | 1-82 | 0.725 | 0.700 | 0.751 |
  | 1-83 | 0.763 | 0.779 | 0.747 |
  | 1-84a | 0.750 | 0.769 | 0.731 |
  | 1-84b | 0.746 | 0.782 | 0.712 |
  | 1-84c | 0.775 | 0.795 | 0.755 |
  | 1-84d | 0.960 | 0.968 | 0.953 |

  The marks come from judging the texture as pairs of voices and each line as a two-part counterpoint:
  - Every tied repeat breaks `OnePerBar`, `FirstBarWholeNote` where it opens the line, and `OneToOne`. `OneToOne` now counts a tie once for each pair that includes the tied voice, so 1-84a's two ties draw four marks.
  - `ConsonantDownbeats` measures every pair, so a fourth between the two upper voices is marked though the bass supports it, as in 1-73 bar 1 (D5 over A4, above D3). A fourth between the cantus and an upper voice is marked too, as in 1-82 bar 2, where G4 sits over D4. Consonance in three parts cannot be judged pair by pair.
  - Inner voices are marked for not ending on the tonic.
  - The bass's leap to the final, in 1-84a, b, and d, is marked under "step up to the final note".
  - The descending minor sixth in 1-84a's top voice is marked, though Salzer and Schachter allow all sixths (p. 4).
  - The top voice beginning on the third is marked by `StartOnPerfectConsonance` in 1-83 and 1-84d.
  - `ApproachPerfectionContrarily` marks 1-84d twice, in the marks starting at bars 9 and 10. The second is the similar motion into the final octave, which Example 1-80 allows. The first is the cantus (F4 to E4) and the bass (D3 to A2) moving down together into the compound fifth of bar 10, while the top voice also moves down (D5 to C♯5). That breaks the first condition the book sets for similar motion between an inner and an outer voice (p. 32), so the Motion criterion would mark the book's own setting. Fux's bass, printed as small notes in bars 8 and 9, has D2 in bar 9 and rises to A2, in contrary motion, so the fault is in the Mozart bass the book gives as the main text.
- **`HeadMusic::Analysis::Sonority#consonant?` cannot serve as it stands.**
  - It raises `TypeError` (from `root_position`, `inversions[nil]`) on every incomplete chord (⁸₅, ⁸₃, ⁸₆, the tripled tone). For Example 1-59 it answers false without raising.
  - It answers false for the major ⁶₃ (E4 G4 C5), the diminished ⁶₃, and the ⁶₄ alike. The ⁶₃ is the chord the book treats as consonant.
  - Nothing in `lib` calls it. Only `sonority_spec.rb` holds it to its answers.
- **What `texture-level-guidelines` gives this story.**
  - A guideline declares a scope (`lib/head_music/style/guideline/scope.rb`). A `scope :texture` guideline is analysed once for each pair of voices that includes a written voice, and each pair is measured where its own two voices attack (`HarmonicContext#pair_positions`). A `scope :flow` guideline, such as `BarCount` or `KeepOneVoiceMoving`, is analysed once for the flow, and its mark can cover every voice.
  - `assess_flow` grades the exercise once (`lib/head_music/style/flow_assessment.rb`). The written voices are every voice without the cantus role, or those named in `voices:`.
  - A guideline can be given its companion (`Guideline#initialize(voice, companion:)`). Without one, a per-voice guideline reads the cantus, or else the first other voice, so in three voices its grade can depend on the order of the voices. The texture story's review graded the same three lines 0.617 and 0.490 in two orders under `FreeSpeciesHarmony`.
- **What it does not give.**
  - Nothing reads a chord: every note sounding in a bar, from the lowest up. That reader belongs to this story.
  - A texture guideline treats every pair alike. It cannot tell the outer pair from an inner one, nor measure a pair against the bass.
  - A fault that is not really pairwise is counted per pair. `AuthenticCadence` and `ClausulaVera` would judge a cadence once for each pair, and a one-voice fault, such as a tie under `OneToOne`, is counted once for each pair the voice is in.
- **The three-voice specs need ties.** The texture story found a pairwise reader that multiplied marks only when a third voice moved in a different rhythm. In first species, a tied repeat is the only place the rhythms differ.
- `higher_voices`, `lower_voices`, and `bass_voice?` exist in `lib/head_music/style/guideline/voice_context.rb`.
- **ABC `V:cantus firmus` sets the cantus role** (`lib/head_music/notation/abc/header.rb`). A `name="cf"` alone does not.

### Settled by `texture-level-guidelines`

- **Who carries a chord's fault: the texture.** A chord rule is a `scope :flow` guideline whose mark covers every note of the chord. A per-voice view sees the marks that touch the voice. This replaces the earlier recommendation to mark both added voices.

### Decisions

Settled with Rob on 2026-12-08.

1. **Each rule names the pairs it measures, as the book does.** The book says "the rules of two-part counterpoint continue in force" (p. 32), and names its exceptions.
   - Parallel and antiparallel perfect consonances and unisons: every pair.
   - Similar motion into a perfect consonance, and the balance of perfect and imperfect consonances: the outer pair. An inner voice against an outer one may approach a perfect consonance in similar motion under the two conditions on p. 32.
   - Consonance: a chord rule judged against the bass, in place of `ConsonantDownbeats` in this guide.
2. **The outer voices are the highest and lowest sounding in each bar.** Where voices cross, the voice sounding lowest is the bass for that bar, for consonance, spacing, balance, and motion alike.
3. **Generic names.** `ThreePartFirstSpeciesMelody` and `ThreePartFirstSpeciesHarmony`, with a composite registered as `three_part_first_species`. Rules that depart from the two-part guides still cite Salzer and Schachter.
4. **`Sonority#consonant?` judges the chord from its bass.** A fourth is a dissonance only above the bass (Rob). It no longer raises on an incomplete or unidentified chord. A sonority is consonant when every interval above the bass is consonant and every interval between the upper voices is consonant, counting a perfect fourth as consonant there. The book's own qualification (pp. 27–28) is what limits the second clause: a dissonance between the upper voices is allowed "only in a triad or ⁶₃ chord", so the seconds and sevenths of Example 1-59 stay dissonant over a supporting bass. That gives:
   - consonant: the major and minor ⁵₃ and ⁶₃, and incomplete chords;
   - dissonant: the ⁶₄, the root-position diminished and augmented triads, the augmented ⁶₃ (its upper voices form a diminished fourth), Example 1-59, and the diminished ⁶₃. The book calls the diminished ⁶₃ dissonant "strictly speaking", and uses it "as if it were a consonance", so `Sonority` answers the theory and the guide admits the chord.
   - The fix changes `consonant?` for its existing callers, which the plan must check.
5. **A melody item that reads another voice reads the one its rule is about.** Today `StartOnPerfectConsonance`, `ConsonantClimax`, and `StepOutOfUnison` read the cantus or else the first other voice, which in three voices depends on the order of the voices.
   - `ConsonantClimax` reads the bass sounding in the bar of the climax.
   - `StepOutOfUnison` reads the voice it shares the unison with.
   - `StartOnPerfectConsonance` leaves this guide. The Beginning criterion covers the first chord as a chord rule.
6. **Example 1-84d is in the fixture twice.** The Mozart bass, as the book prints it, draws the similar-motion mark of bars 9–10, named in the spec with the reason it stays. Fux's bass, from the small notes in bars 8 and 9, makes a second row that draws no such mark. The Motion rule stays as the text states it.

### Settled while planning

Settled with Rob on 2026-12-08, after the plan's measurement.

1. **Example 1-82 draws the tie mark only.** The doubled sixth of bar 4 and the bass's recurring A are gains the text describes, not rules.
2. **The exception for wide upper voices covers the entering chord only.** 1-84b's bars 6 and 7 draw a light mark, named in the spec.
3. **Four criteria were added or reworded:** a rule for the last chord, "upper voice" for "inner voice", a repeated pitch counted as a tie, and the measure of the outer voices' balance.
4. **The book's exercises are not asked to draw no mark.** Rob asked whether that criterion was mistaken. It was: the scan confirms that 1-84a–d break rules the text states. Loosening the run of like intervals to four would pass 1-84c and fail the criterion for 1-72, which the text condemns for exactly four tenths, so the rules stay as stated and each mark is named.

### Sources

- Felix Salzer and Carl Schachter, *Counterpoint in Composition* (1969), pp. 25–38, "Three-Part Counterpoint, First Species", and p. 19, "Use of Tied Notes". Pages were confirmed on the rendered scan.
- A Markdown transcription of pp. 25–38, with every example (1-50 to 1-84) in ABC, is in `~/Documents/_music-study/counterpoint/` beside the scan: `Salzer-Schachter-pp25-38-three-part-first-species.md` and `Salzer-Schachter-pp25-38-examples.abc`. It stays out of this repository. Each chord in it was checked with head_music, and the only dissonances are the ones the text presents. Example 1-84d is the Fux–Mozart setting; in bars 8 and 9 the book prints Fux's own bass as small notes.
- Fux's three-voice first species in *Gradus* can serve as a second author's evidence, as evidence rather than oracle: a mark on a Fux line is a finding, not a rule change.
- `references/` has no three-part survey yet. If the plan writes one, it quotes only short passages with page numbers.

## Implementation Plan

### Approach

A reader gives the notes sounding at each attack, from the lowest up, and the rules about a chord are `scope :flow` guidelines over it, each mark covering every note of the chord. A rule that holds for every pair of voices stays `scope :texture`, and a rule of the outer pair is a flow guideline that reads the reader's lowest and highest notes, since the outer voices are found bar by bar (decision 2). Two new guides and their composite are registered beside the two-part first species guides.

The closest existing features are `FirstSpeciesMelody`, `FirstSpeciesHarmony`, and the `first_species` composite for the guides, and `KeepOneVoiceMoving` and `BarCount` for a guideline that reads every voice once.

### What the measurement found

On 2026-12-08, at `ee250b7d`, a throwaway chord reader and each rule in the criteria were run over the transcription's examples. Examples 1-63, 1-82, 1-83, and 1-84a–d were then confirmed note by note on the rendered scan (pp. 29, 36, and 37), so each mark in the table below is the book's and not the transcription's.

- **The stated rules mark four of the book's five model exercises.** No chord in 1-83 or 1-84a–d is dissonant, and none breaks the rules on tripled tones, unisons, doubling, the first chord, the cadence, or cross relations. These marks remain:

  | Exercise | Mark | Rule (page) |
  |---|---|---|
  | 1-83 | none from a chord or motion rule | |
  | 1-84a | four incomplete chords in a row, bars 4–7 | "no more than two" (p. 28) |
  | 1-84b | upper voices more than an octave apart in bars 5–7 | "within the compass of an octave" (p. 30) |
  | 1-84c | three incomplete chords in a row, bars 5–7 | p. 28 |
  | 1-84c | four consecutive tenths between the middle voice and the bass, bars 3–6 | "no more than three" (p. 32) |
  | 1-84d, either bass | six of eleven outer-voice intervals perfect | p. 31 |
  | 1-84d, Mozart bass | similar motion into the fifth of bar 10 | p. 32 |

- **How firmly the text words each rule its exercises break.**
  - The run of incomplete chords is "a good rule of thumb" (p. 28). 1-84a and 1-84c exceed it, with four and three.
  - The upper voices' octave is "a general rule" with an exception (p. 30). 1-84b outlasts the exception by two bars.
  - The run of like intervals is worded firmly: "the prohibition of more than three consecutive intervals of the same kind between any two parts must also be maintained" (p. 32). The four tenths of 1-84c lie between the middle voice and the bass, in the pattern minor, major, minor, minor, which is the pattern Example 1-72 condemns between the outer voices. The two-part text is looser: "in general", and four "might prove acceptable" over an unusually long cantus (p. 17).
  - The balance of the outer voices is a "should" (p. 31). Only 1-84d fails it, and that exercise is Fux's.
  - A web search found no published errata or commentary on these examples. Magnuson's *Sound Patterns* agrees that three-voice intervals are judged from the bass and that an inner voice may reach a perfect consonance in similar motion with an outer one; it does not restate the limit of three for three voices.
- **Example 1-73's outer voices fail only when every bar is counted.** Six of its eleven outer intervals are perfect, which is the text's "most of these". Of the nine middle bars, four are. `PreferImperfect` divides the middle bars' perfect intervals by all the bars, and would pass it at 0.36. The measure that marks 1-73 also marks 1-84d.
- **Wide spacing.** The outer voices of 1-84b stand a seventeenth apart in bars 2 and 5, and those of 1-84c in bar 6. In each the top voice is on its highest pitch or the bass on its lowest. The upper voices exceed an octave in 1-84a bar 6 and in 1-84b bars 5–7; each run is entered by the top voice rising while the middle falls, which is the exception the text gives (p. 30, Example 1-70).
- **Example 1-82.** Its top voice ties three times, against the "not more than twice" of p. 19. No stated rule marks the sixth with doubling in bar 4, which p. 29 calls "perfectly admissible" in the middle, and no rule separates the bass's recurring A from the A that 1-83's top voice sounds in three bars.
- **The motion rule holds as stated.** Example 1-74 draws no mark, the first two progressions of 1-75 draw one each for the top voice's skip, and the two marked "better" draw none. The cadences of 1-78 to 1-80 draw none, given an exception for similar motion into the final octave over a bass leap of a fourth or fifth.
- **The pairwise guidelines that stay draw no mark on the five exercises:** `NoParallelPerfectOnDownbeats`, `NoUnisonsInMiddle`, `AvoidDoubledLeadingTone`, `AvoidCrossingVoices`, `AvoidOverlappingVoices`. `KeyFinder` reads each exercise as one region in its own key.
- **`PreferContraryMotion` is wrong pair by pair.** It marks the cantus and bass of 1-84a and two pairs of 1-84b. Three voices cannot all move contrarily. Between the outer voices alone, direct motion is at most 3 of 8 in every exercise.
- **`NoParallelPerfectOnDownbeats` already marks antiparallel fifths and octaves**, since it compares simple numbers and not directions. It misses a unison moving to an octave (p. 18), and it calls a restruck pitch against an octave leap parallel, since only a tied note counts as held.
- **Corrections to the Notes above.** The first two are corrected in place.
  - `Sonority#consonant?` answers false for Example 1-59 and does not raise: its first clause fails before `root_position` is reached. It raises only for the incomplete chords.
  - Nothing in `lib` calls `Sonority#consonant?`. `pitch_collection.rb` builds the sonority, and the other files the note named use the word for something else.
  - Of the three melody items in decision 5, only `StepOutOfUnison` reads one companion. `ConsonantClimax` and `StartOnPerfectConsonance` ask `bass_voice?`, which reads every other voice. The melody items gave the same marks in all six orders of 1-67a, 1-83, 1-84c, and 1-84d. The decision's outcomes stand.
  - A flow guideline's per-voice assessment shows every mark, whether or not it touches the voice. `BarCount.with(3)` over a five-bar flow of three voices shows each voice one mark covering the notes of all three.

### Steps

1. **Capture before the first edit.** Save `GuideGrading.rows` and the marks of every registered guide on the book's exercises, outside the repository. Every later step diffs against it, one cause per capture.
2. **Add the fixture.** `SALZER_SCHACHTER_THREE_PART_FIRST_SPECIES_EXAMPLES` in `spec/spec_helper.rb`, with a helper that builds a three-voice flow through `HeadMusic::Notation::ABC.parse` and names the cantus voice `V:cantus firmus`.
   - Exercises: 1-63a, 1-63b, both versions of 1-72, 1-73, 1-82, 1-83, 1-84a–d, and 1-84d with Fux's bass.
   - Progressions, each its own flow so that no motion is read across a double bar: 1-74, 1-75, 1-76, and 1-78 to 1-80.
   - Chords for the consonance specs: 1-52 to 1-62 and 1-64 to 1-68.
   - Confirm 1-72 and 1-73 on the rendered page before pinning them (p. 31, PDF page 48). The others are confirmed.
3. **Judge a sonority from its bass** (decision 4). `lib/head_music/analysis/sonority.rb`: consonant when every interval above the bass is consonant and every interval between the upper pitches is consonant or a perfect fourth. It answers for an incomplete or unidentified chord and never raises. `spec/head_music/analysis/sonority_spec.rb` flips for the major and minor ⁶₃.
4. **Read what sounds together.**
   - New `lib/head_music/analysis/simultaneity.rb`: the notes sounding at a position, lowest first, each with its voice. It answers `bass_note`, `top_note`, `inner_notes`, `intervals_above_bass`, `upper_intervals`, `outer_interval`, `sonority`, `complete?`, `tripled?`, `doubled_spellings`, and `unisons`. `PitchCollection` cannot serve, since it drops a unison.
   - New `lib/head_music/style/guideline/chord_context.rb`, included by the guidelines that need it as `BarSpan` is: `simultaneities`, one for each moment any voice attacks, and `chords`, those in which every voice of the flow sounds, with `first_chord`, `last_chord`, and `middle_chords`.
   - Where two voices share the lowest or highest pitch, the outer voice is the one that lies outside in the nearest chord where they differ, so the answer does not depend on the order of the voices. Examples 1-80b and 1-80c pin it.
   - One walk along each voice, pinned by a call count.
   - Add both files to the load order in `lib/head_music.rb`. This commit and step 5 are the base that the guideline steps share.
5. **Show a voice the flow marks that touch it.** `Guideline.assess(voice, …)` in `lib/head_music/style/guideline.rb` keeps, for a `scope :flow` guideline, the marks whose voice events include one of the voice's, and scores those. This applies decision 1 of `texture-level-guidelines` to the flow scope. Diff the capture: `BarCount` and `KeepOneVoiceMoving` are the two guidelines it can move.
6. **The chord rules**, each a `scope :flow` guideline in `lib/head_music/style/guidelines/` with its spec, one commit each:

   | Guideline | Marks | Strength | Page |
   |---|---|---|---|
   | `ConsonantChords` | a chord that `Sonority#consonant?` refuses, the diminished ⁶₃ excepted | strong | 26–28 |
   | `AvoidTripledTones` | a tone tripled outside the first and last chords | strong | 28–29 |
   | `AvoidOpenFifthChords` | a fifth with doubling outside the first and last chords | weak: "very occasionally" | 29 |
   | `LimitConsecutiveIncompleteChords.with(maximum: 2)` | a longer run of incomplete chords | weak: "a good rule of thumb" | 28 |
   | `FrameWithTonicChords` | a first or last chord without the tonic in the lowest voice, with a tone other than the tonic, third, or fifth, or doubling any tone but the tonic; one violation key for each end | strong | 27, 29, 30, 32–33 |
   | `LimitOuterVoiceSpacing` | outer voices closer than a fifth outside the first and last chords; outer voices more than two octaves apart unless the top voice is on its highest pitch or the bass on its lowest | strong | 30 |
   | `KeepUpperVoicesWithinOctave` | upper voices more than an octave apart, unless the top voice rose and the middle fell into the chord | weak: "as a general rule" | 30 |
   | `LeadingToneCadence` | a next-to-last chord that is incomplete, dissonant, or lacks the second degree or the leading tone, or either of those tones not stepping to the tonic; the leading tone by mode as `ClausulaVera` reads it | strong | 33–34 |
   | `AvoidCrossRelations` | a tone and its chromatic alteration in consecutive chords, in one voice or two | strong | 34 |
   | `VoiceCount.with(3)` | a gate: the flow has three voices that sound | | |

7. **The rules of pairs.**
   - New `LimitSimilarMotionToPerfection`, `scope :flow`: similar motion into a perfect consonance between the outer voices, except into the final octave or unison over a bass leap of a perfect fourth or fifth (p. 34). Between an inner and an outer voice it is marked unless the other outer voice moves contrarily and, for the top and middle pair, the top voice steps (p. 32). A voice that holds or repeats its pitch has not moved.
   - New `PreferImperfectOuterIntervals`, `scope :flow`, weak: marked when at least half of the outer intervals, counting every chord, are perfect (p. 31).
   - New `LimitParallelImperfectConsonances.with(maximum: 3)`, `scope :texture`, weak: more than three consecutive intervals of one number between two voices that both move (pp. 17 and 32).
   - `NoParallelPerfect`: a unison and an octave are the same kind, and a restruck pitch is held. Diff the capture and read each moved row.
   - `AvoidDoubledLeadingTone.with(passing: false)`: the book forbids the doubling "under any circumstances" (p. 30), where Kennan allows a stepwise passing in contrary motion. The default keeps Kennan's exception.
8. **The melody rules.**
   - New `OnePerBarWithTies`: every bar from the voice's first to its last holds one whole note or the continuation of one tied from the bar before. It stands in for `FirstBarWholeNote`, `OnePerBar`, and `NoteFillsFinalBar`.
   - New `LimitTies.with(maximum: 2)`, weak (p. 19): more ties than the maximum, or a tone held longer than two bars.
   - `StepOutOfUnison` reads every other voice, so it finds the unison whichever voice shares it.
   - `ConsonantClimax`: a voice may take a low point for its climax when it sounds the lowest note in that bar (decisions 2 and 5). Diff the capture.
9. **The guides.**
   - `lib/head_music/style/guides/three_part_first_species_melody.rb`, a `SpeciesMelody`.
     - Gate: `MELODIC_GATES`.
     - Primary: `OnePerBarWithTies`, `LimitTies.with(maximum: 2)`.
     - Secondary: `MOVING_MELODIC_CRAFT` without `AlwaysMove`, `NoRestsAfterNote`, `EndOnTonic`, `NoteFillsFinalBar`, `StartOnPerfectConsonance`, and `StepUpToFinalNote`, and with `SingableIntervals` configured to allow both sixths in both directions (p. 4). The first and last chords and the cadence are judged as chords.
   - `lib/head_music/style/guides/three_part_first_species_harmony.rb`, a `SpeciesHarmony`.
     - Gate: `HARMONIC_GATES` and `VoiceCount.with(3)`.
     - Primary: the nine chord rules of step 6, `NoUnisonsInMiddle`, and `AvoidDoubledLeadingTone.with(passing: false)`.
     - Secondary: `NoParallelPerfectOnDownbeats`, `LimitSimilarMotionToPerfection`, `PreferImperfectOuterIntervals`, `LimitParallelImperfectConsonances.with(maximum: 3)`, `AvoidCrossingVoices`, `AvoidOverlappingVoices`.
     - It does not hold `ConsonantDownbeats`, `ApproachPerfectionContrarily`, `PreferImperfect`, `PreferContraryMotion`, or `OneToOne`, each of which measures every pair alike. `spec/head_music/style/guides/base_spec.rb` exempts it from the harmonic core by name, with its rules written out as the eighteenth-century guides' are.
   - `lib/head_music/style/guide.rb`: both classes in `GUIDE_CLASSES` after the first species guides, and `"three_part_first_species"` in `COMPOSITE_MEMBERS`. `lib/head_music.rb`: the load order.
   - Strings for the two guides, the composite, and each new guideline in all seven files of `lib/head_music/locales/`.
   - Regenerate `spec/fixtures/style/corpus_fitness.json` and confirm, by a diff keyed on corpus and guide, that the only new rows are the three new guides' and that no other row moved beyond what steps 5, 7, and 8 defended.
10. **Pin the book's exercises.** New `spec/head_music/style/guide_three_part_first_species_examples_spec.rb`, as `guide_fifth_species_published_examples_spec.rb` does for fifth species: every mark on each exercise named with its reason.
11. **Write the survey.** `references/three-part-first-species-counterpoint.md`: each rule with its page, its guideline, and its strength, and the marks the book's own exercises draw. Short quotations only.
12. **Document.** README: the new guide in the Style Analysis section. CHANGELOG, written from the captured diff: the guides, the reader, each new guideline, and **Breaking.** for `Sonority#consonant?` and for any call valid in v24.0.0 that answers differently.
13. **Check quality.** `bundle exec rake validate` by its exit status, `bundle exec rake` for coverage, and the RubyCritic grade of every touched file.

Steps 6, 7, and 8 touch disjoint guideline files once steps 4 and 5 are committed, so they can be shared among agents. The seven locale files are shared, so the coordinator adds the strings.

### Rests, ties, and repeated pitches

- A tied whole note is one note that sounds in both bars. The reader finds it in each chord, a motion rule reads it as held, and `OnePerBarWithTies` accepts it.
- A pitch struck again has not moved, for the motion and parallel rules alike. It counts as a tie for `LimitTies`, since p. 19 speaks of "tied (or repeated)" notes.
- A moment at which a voice is silent is not a chord, and the chord rules pass over it. `OnePerBarWithTies` marks the bar in that voice's melody assessment.
- Each new walk is probed with a tie in each voice, a rest in each voice, and a third voice in half notes.

### Data model changes

- `HeadMusic::Analysis::Simultaneity`, new.
- `Sonority#consonant?` answers from the bass.
- Three registry entries: `three_part_first_species_melody`, `three_part_first_species_harmony`, and the composite `three_part_first_species`.
- A flow guideline's per-voice assessment holds only the marks that touch the voice.
- Options `passing:` on `AvoidDoubledLeadingTone`.
- No change to `Mark`, `GuideItemAssessment`, or `FlowAssessment`.

### Tests

- `spec/head_music/analysis/simultaneity_spec.rb`: the order of the notes, a unison, a crossing, a silent voice, and the tie-break.
- `sonority_spec.rb`: every chord of Examples 1-52 to 1-62 and 1-64 to 1-68, by the answer decision 4 gives it.
- A spec for each new guideline, built from the book's chords and progressions through ABC. For each clause, revert it and confirm an example fails.
- `spec/head_music/style/guides/three_part_first_species_melody_spec.rb` and `three_part_first_species_harmony_spec.rb`: the tiers, and the criteria one by one.
- The examples spec of step 10:
  - 1-83 and 1-84a–d, with every mark named.
  - 1-84d twice, with and without the similar-motion mark.
  - 1-63a and 1-63b, 1-72, 1-73, 1-74, 1-75, and 1-82.
  - The cantus in the lowest voice (1-84c), the middle (1-83), and the highest (1-72, second version).
  - The same three lines in all six orders, with and without a cantus role: one grade to twelve places and one set of marks.
  - `guide.assess(voice)` shows each voice the chord marks, and no mark of a pair it is not in.
  - Half melody, half harmony, and no assessment of the cantus voice.
- `scope_spec.rb`: the new texture and flow guidelines join the pinned lists, and `StepOutOfUnison` stays among the per-voice readers.
- `base_spec.rb`: nineteen melodic guides and twelve harmonic ones, and the written-out rules of the new harmony guide.
- `guide_texture_symmetry_spec.rb` covers the new texture and flow items through the registry.

### Risks and open questions

- **Eighteen new entries in seven languages.** Fourteen guidelines, a gate, and three guide entries. The vocabulary sweep fails a fallback, so each lands in every locale with its guide.
- **RubyCritic sits on its floor.** This story adds a reader and fifteen guideline files. Run `/critic` before step 4, and watch `guideline.rb`, which gains the mark filter.
- **Three shared guidelines change**: `NoParallelPerfect`, `ConsonantClimax`, and `StepOutOfUnison`. Each can move a two-part grade. A moved corpus row is read as music and defended or the change is narrowed.
- **The per-voice filter of step 5** changes what `BarCount` and `KeepOneVoiceMoving` show a voice whose notes a mark does not touch.
- **Modes.** The book's exercises are major, minor, and Fux's dorian. `LeadingToneCadence` follows `ClausulaVera` for the Phrygian cadence, which no fixture here exercises.
- **The name `Simultaneity`.** It holds notes with their voices, where `Sonority` holds pitches. `Chord` is the book's word, but a moment with a silent voice is not one.
- **The two-part first species guide lacks the rule against more than three parallel imperfect consonances** (p. 17). Adding `LimitParallelImperfectConsonances` there moves every first species row of the corpus for a cause of its own, so it is left for a story of its own.
- **Example 1-63b.** The transcription calls it the opening of an exercise. On the scan it is five bars ending at a double bar, with the tripled tonic in the fifth and "etc." after it, and its last two chords make the cadence of Example 1-80. The spec treats its fifth bar as the last.

### Departures from the plan

Recorded while implementing, 2026-12-09.

- **The fixture lives in `spec/support/salzer_schachter_three_part_examples.rb`,** not in `spec/spec_helper.rb` as the criterion's precedent has it. `spec/support/` is loaded by the helper, and the file holds some fifty flows.
- **The per-voice filter applies to guidelines that include `ChordContext`,** not to every `scope :flow` guideline. `BarCount` and `KeepOneVoiceMoving` keep showing every mark: a halt is the fault of a voice that rests through it, though the mark touches none of its notes. The risk the plan named for those two did not arise.
- **`OnePerBarWithTies` reads from bar 1 to the voice's last bar,** so it stands in for `FirstBarWholeNote` and `NoteFillsFinalBar` as well as `OnePerBar`. Its strings name no note value.
- **The three guides are taught guides for the string specs,** so every translated locale carries their names, instructions, and primary items. That brought translations of `NoUnisonsInMiddle` and `AvoidDoubledLeadingTone` with it: seventeen guideline entries in each of five locales, not fourteen.
- **`LimitSimilarMotionToPerfection` leaves the same perfect consonance twice to `NoParallelPerfect`,** so a parallel is marked once.
- **`ConsonantClimax` asks that the low point sound strictly beneath every other voice.** A line beside its own double is not the lower counterpoint.
- **The melody marks on the book's exercises are pinned, not removed.** `FrequentDirectionChanges` marks the top voice of 1-83 and the bass of 1-84b, `ConsonantClimax` the top voice of 1-84d for a peak on the second degree, and `MostlyConjunct` its bass under either setting. These are the two-part craft the guide keeps; the book faults only a peak on the leading tone (p. 8). The criterion that "1-83 draws none from the harmony guide" holds.
- **The Mozart bass of 1-84d moves D4 to A3 in the fixture,** read from the scan. The first probe's note of "D3 to A2" came from the ABC transcription, an octave low.
- **The two spacing rules mark the pair at fault, not the whole chord.** `LimitOuterVoiceSpacing` marks the bass and top notes and `KeepUpperVoicesWithinOctave` the two upper ones, so the voice between or beneath is not shown a fault it has no part in. The criterion was reworded to match after the review.
- **`OnePerBarWithTies` reads to the last bar any voice of the flow sounds in,** changed after the review, so a voice that stops early is marked for each bar it leaves empty. The chord rules still pass over those bars, as planned.
- **The harmony guide's spec pins its tiers and configuration,** and the criteria are held one by one in each guideline's spec. The tie-break of a unison is pinned with Examples 1-80b, 1-80d, and 1-67a.
- **Two chords are too few for the guide's gate,** so the spec asks the guide's own `LimitSimilarMotionToPerfection` item about Examples 1-74 and 1-75.

## Review

Reviewed 2026-12-09 at `9bc4bf61`, against the merge-base `8fa6a728`. The tree was clean. An independent reader judged the criteria and probed the guide; each finding below was then checked in the source or run again. `bundle exec rake validate` exits 0: 22457 examples, no failures, RuboCop clean, RubyCritic 84.07.

No criterion is unmet. Two are partial.

### Criteria

Paths are under `lib/head_music/style/` and `spec/head_music/style/` unless given in full.

| # | Criterion | Verdict | Evidence |
|---|---|---|---|
| 1 | Registered guide, one `assess_flow`, cantus in any voice, half melody and half harmony | ✅ | `guide.rb` registry; `guide_three_part_first_species_examples_spec.rb:165-194` |
| 2 | A chord's fault belongs to the texture | ⚠️ | `guideline/chord_context.rb:12-16`; `guideline/chord_context_spec.rb:57-82`. Partial: the two spacing rules mark the pair at fault, not every note of the chord (finding 3) |
| 3 | Consonance is judged against the bass | ✅ | `lib/head_music/analysis/sonority.rb:99-105`; `guideline/chord_context.rb:52-54`; `guidelines/consonant_chords_spec.rb:10-39` |
| 4 | Incomplete chords | ✅ | `guidelines/avoid_tripled_tones.rb:13-15`, `avoid_open_fifth_chords.rb:10-21`, `frame_with_tonic_chords.rb:42-46`, `limit_consecutive_incomplete_chords.rb:28-31` |
| 5 | Unisons and doubling | ✅ | `guides/three_part_first_species_harmony.rb:26-27`; `guidelines/frame_with_tonic_chords.rb:45` |
| 6 | Spacing | ✅ | `guidelines/limit_outer_voice_spacing.rb:38-49`, `keep_upper_voices_within_octave.rb:25-38`, and their specs |
| 7 | Outer voices | ✅ | `guidelines/prefer_imperfect_outer_intervals.rb:19`, `limit_parallel_imperfect_consonances.rb:31-42`; examples spec `:120-133` |
| 8 | Motion | ✅ | `guidelines/no_parallel_perfect.rb:25-46`, `limit_similar_motion_to_perfection.rb:103-119`; examples spec `:143-149` |
| 9 | Beginning | ✅ | `guidelines/frame_with_tonic_chords.rb:42-46`; `guidelines/frame_with_tonic_chords_spec.rb:13-55` |
| 10 | Last chord | ✅ | the same guideline; spec `:57-78` |
| 11 | Cadence | ✅ | `guidelines/leading_tone_cadence.rb:28-60`; `guidelines/leading_tone_cadence_spec.rb:22-83`. The eleven fixtures of 1-78 to 1-80 draw no mark |
| 12 | Cross relation | ✅ | `guidelines/avoid_cross_relations.rb:16-29`; `guidelines/avoid_cross_relations_spec.rb:9-31` |
| 13 | Added voices are judged as three-part lines | ✅ | `guides/three_part_first_species_melody.rb:8-38`, `guidelines/limit_ties.rb:47-66`, `one_per_bar_with_ties.rb:12-24`; `guides/three_part_first_species_melody_spec.rb:36-73` |
| 14 | The book's exercises are a fixture | ⚠️ | `spec/support/salzer_schachter_three_part_examples.rb`; examples spec `:42-108`. Partial: the Fux-bass row of 1-84d pins its texture marks only (finding 5) |
| 15 | The order of the voices does not matter | ✅ | examples spec `:197-221`, `:112-118`, `:153-159`. The reviewer's 440 random flows, in six orders and four cantus settings, gave no difference in grade or marks |

### Findings

1. **A voice that stops early draws no mark, and the bars after it are not judged.** Reproduced. `OnePerBarWithTies` walks to the voice's own last bar (`guidelines/one_per_bar_with_ties.rb:15`), and `ChordContext#chords` drops every moment with a voice silent (`guideline/chord_context.rb:28-30`). With `e|f|e|d|e|d|e|d|c|]` over `c|c|c|B|c|z|z|z|z|]` over a cantus `C|A,|C|G,|C|C|D|C|C|]`, the flow grades 0.932. Bars 6 to 9 draw nothing, neither for the missing voice nor for the ninths of the two that remain, and the last-chord and cadence rules read bars 4 and 5. The plan's section on rests says `OnePerBarWithTies` marks a silent bar; it does for a rest at the start or in the middle.
2. **The README says the choice of cantus does not change the grade.** Reproduced. `README.md:172`: "The order of the voices in the flow does not matter, and neither does which of them is the cantus firmus." Example 1-84d grades 0.9714, 0.9663, and 0.9727 with the cantus on top, in the middle, and below, and 0.9701 with none: harmony holds at 0.9562 and the melody half follows the voices graded. `CHANGELOG.md:12` reads the same way. What holds is the order of the voices under one choice of cantus.
3. **The spacing marks cover the pair, where criterion 2 says every note of the chord.** `guidelines/limit_outer_voice_spacing.rb:26` marks the bass and top notes, `keep_upper_voices_within_octave.rb` the two upper ones, and `guidelines/limit_outer_voice_spacing_spec.rb:56` pins that the middle voice is not shown the mark. `CHANGELOG.md:18` words it as "the notes at fault". The Departures section does not record it. The code reads as the better answer; the criterion's wording should give.
4. **`FrameWithTonicChords` reads the numbers of the intervals, not their qualities** (`guidelines/frame_with_tonic_chords.rb:17, 44`). An opening C, E♭, G in C major passes it. In a written voice the melody guide's `Diatonic` marks the E♭; in the cantus nothing does.
5. **Marks the examples spec leaves unnamed.**
   - The Fux-bass row of 1-84d (`:104-108`) asserts texture marks only. Its melody marks, `ConsonantClimax` on the top voice in bar 8 and seven `MostlyConjunct` on the bass, are pinned nowhere.
   - Example 1-63b draws `FrameWithTonicChords` on bar 1 (C4 G4 C5 in F), and the spec at `:116` looks only for `AvoidTripledTones`. The fixture matches the scan (p. 29): the example is the close of an exercise, so its first bar is no opening and the mark comes from reading a fragment as a whole. The first version of 1-72 draws frame and cadence marks for the same reason, behind an `include`.
6. **Four mutants survive the specs,** of 63 the reviewer ran. The lines were confirmed in the source; the run was not repeated.
   - `guidelines/limit_similar_motion_to_perfection.rb:62`: dropping `leap.perfect? &&`. No spec has a bass leaping a tritone into the final octave.
   - `guidelines/leading_tone_cadence.rb:47`: dropping `tonic?(final) &&`. No spec has a second degree stepping to a tone other than the tonic.
   - `guidelines/consonant_climax.rb:64`: `all?` to `any?`. No spec has a low point sounded twice, lowest only once.
   - `lib/head_music/analysis/simultaneity/walk.rb:68`: the later of two equally near moments first. "The earlier" is asserted nowhere.
7. **The survey omits a pinned mark.** Section 7 of `references/three-part-first-species-counterpoint.md` lists the melody marks of 1-83 and 1-84d and not the `FrequentDirectionChanges` on the bass of 1-84b, which the examples spec pins at `:60`.
8. **Small departures not recorded.** `guides/three_part_first_species_harmony_spec.rb` pins tiers and configuration, where the plan asked for the criteria one by one. The tie-break is pinned with 1-80b, 1-80d, and 1-67a, not 1-80c. `Simultaneity#inner_notes`, `#upper_intervals`, `#unisons`, and `#voices` have no caller in `lib`.

### Found sound

- The shared guidelines, run against a copy of the merge-base over 120 random flows and nine guides: every difference matches a CHANGELOG entry.
- `spec/fixtures/style/corpus_fitness.json` gains 588 lines and loses none.
- Crossing voices, ties, restruck pitches, rests, and a third voice in half notes raise nothing, and flows of two and four voices are not graded.
- Every new English key is present in de, es, fr, it, and ru.

### Fixed after the review

On 2026-12-09, one commit for each.

- Finding 1: `OnePerBarWithTies` reads to the flow's last bar. The flow of the finding now grades 0.819, with a mark on each of bars 6 to 9.
- Findings 2 and 7: the README, the CHANGELOG, and the survey.
- Findings 5 and 6: the marks are named and the four mutants fail.
- Findings 3 and 8: the criterion is reworded and the departures recorded.
- Finding 4 stands. A check of quality would mark the raised third on which Fux closes a minor mode, and `ConsonantChords` already marks a first or last chord with a diminished or augmented fifth. What remains is an altered third in a cantus, which is given and not written.

## Learnings

### What went well

- **Name every mark a source's model exercises draw, with its rule and page, rather than asking that they draw none.** Four of the book's five three-part exercises break rules its text states, as the scan confirmed. Loosening the run of like intervals to four would have passed 1-84c and failed 1-72, which the text condemns for exactly four tenths.
- **Rob accepts a criterion reworded to fit the better code, and a finding left standing with its musical reason recorded.** The spacing marks cover the pair at fault, not the whole chord. `FrameWithTonicChords` does not check the quality of the third, since Fux closes a minor mode on a raised third.

### What was surprising

- **"The chord rules pass over a moment with a voice silent" needs a rule that owns those bars.** A voice that stopped early drew no mark until the review, since `OnePerBarWithTies` read only to that voice's own last bar. The review's flow, with four empty bars, graded 0.932, and 0.819 once the rule read to the flow's last bar.
- **In three voices, the order of the voices and the choice of cantus are different invariants.** The harmony half holds whichever voice is the cantus, but the melody half follows the voices graded: 1-84d grades 0.9714, 0.9663, and 0.9727 with the cantus on top, in the middle, and below. The README and CHANGELOG claimed both until the review ran it.

### What to do differently

- **When a per-voice guideline starts reading other voices of the flow, add it to the per-voice readers pinned in `spec/head_music/style/guideline/scope_spec.rb`, and expect `spec/fixtures/style/corpus_fitness.json` to move.** `OnePerBarWithTies` did both when it began reading `voices` to find the flow's last bar: the synthetic `against-cantus-4` row, four notes against a full cantus, fell from 0.962 to 0.610 under the three-part melody guide. The spec runs aimed at the change missed both; only the full `rake validate` showed them.
- **Assert the whole mark list for a fragment the book prints between double bars.** Graded as a whole exercise, a fragment draws first-chord and cadence marks. Example 1-63b, the close of an exercise, draws `FrameWithTonicChords` on its first bar, which a spec that looked only for `AvoidTripledTones` left unnamed until the review.
