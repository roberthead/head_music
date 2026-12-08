<!--
metadata:
  created_at:   2026-12-07T17:54:29-08:00
  activated_at: 2026-12-08T14:25:53-08:00
  planned_at:
  finished_at:
  updated_at:   2026-12-08T15:02:00-08:00
-->

# Story: Three-Part First Species Guide

## Summary

AS a counterpoint student writing two voices against a cantus firmus
I WANT a guide that grades three-part first species by the rules Salzer and Schachter teach
SO THAT my exercises are judged as three-voice chords, not as two duets that each happen to include the cantus

## Acceptance Criteria

- A registered guide grades a three-voice first-species exercise with one `assess_flow`, with the cantus in the lowest, middle, or highest voice. The grade is half melody, from the two added voices, and half harmony, from the texture. The cantus voice is never graded.
- **A chord's fault belongs to the texture.** A rule about the chord, such as consonance against the bass, an incomplete chord, doubling, or spacing, is judged once for the flow. Its mark covers every note of the chord, and `guide.assess(voice)` shows a voice the marks that touch its notes.
- **Consonance is judged against the bass.** Each chord must be a major or minor triad in ⁵₃ or ⁶₃ position, a diminished ⁶₃, or an incomplete chord. A fourth between the upper voices draws no mark when the bass supports it (pp. 27, 29), and neither does a tritone between the upper voices of a diminished ⁶₃ (p. 27). The guide marks the root-position diminished triad, the augmented triad and its ⁶₃, the ⁶₄, and any chord that is not a triad, such as Example 1-59 (pp. 27–28).
- **Incomplete chords.** A tripled tone is marked anywhere but the first or last bar. A doubled fifth outside those bars is marked more lightly than a tripled tone, because the book allows it "very occasionally". A doubled sixth is marked in the first or last bar. More than two incomplete chords in a row are marked (pp. 28–29).
- **Unisons and doubling.** A unison is marked anywhere but the first or last bar, and in those bars it may only double the tonic. A doubled leading tone is marked anywhere. An incomplete chord in the first or last bar must double the tonic (pp. 29–30).
- **Spacing.** Outside the first and last bars, outer voices less than a fifth apart are marked. Outer voices more than two octaves apart are marked except at a climax, and upper voices more than an octave apart are marked more lightly (p. 30).
- **Outer voices.** They are held to the two-part rules: perfect and imperfect consonances in balance, with imperfect ones predominating, and no more than three consecutive intervals of the same kind between any two voices. Examples 1-72 (too many tenths) and 1-73 (too many perfect intervals) each draw the mark the text gives them (pp. 31–32).
- **Motion.** Parallel and antiparallel perfect consonances are marked between any two voices. Similar motion into a perfect consonance between the outer voices is marked as in two-part writing. Between an inner and an outer voice it draws no mark when two things hold: the other outer voice moves in contrary direction, and, if the pair is top and middle, the top voice moves by step. The guide pins Examples 1-74 and 1-75 (p. 32).
- **Beginning.** The first chord has the tonic in the lowest voice and doubles no tone but the tonic. The top voice may begin on the third (pp. 32–33, Example 1-77).
- **Cadence.** The penultimate chord is complete and consonant (a diminished ⁶₃ counts as consonant) and holds the second degree and the leading tone, raised in minor. Each of those two steps to the tonic. The forms in Examples 1-78 to 1-80 draw no mark, including the bass leaping a fourth or fifth to the tonic and the similar motion into the final octave (pp. 33–34).
- **Cross relation.** In minor, a natural seventh in the bar before the raised seventh is marked, whether it sits in the same voice or in another (p. 34).
- **Added voices are judged as three-part lines.** The melodic guide's ruleset is the one stated for the three-part case:
  - An inner voice may end on the third or fifth.
  - The lowest voice may reach the final by a leap of a fourth or fifth.
  - The top voice may begin on the third.
  - A tied repeat, which the book allows twice in an exercise (p. 19), is one note held, not a rhythm fault.
- **The book's exercises are a fixture,** following the precedent of `SALZER_SCHACHTER_FIFTH_SPECIES_EXAMPLES` in `spec/spec_helper.rb`.
  - Examples 1-83 and 1-84a–d draw no mark for any rule the text states. Each mark that remains is named in the spec, along with the reason it stays.
  - Example 1-84d appears twice: with the Mozart bass the book prints, whose similar motion into the fifth of bar 10 is marked and named, and with Fux's bass from the small notes, which draws no such mark.
- **The order of the voices does not matter.** The same three lines get the same grade and marks in whatever order the flow lists them.
  - Example 1-82 draws the faults the text names: the static opening of tied pairs, the repeated A in the bass, and the incomplete chord in bar 4.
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
  - It raises `TypeError` (from `root_position`, `inversions[nil]`) on every incomplete chord (⁸₅, ⁸₃, ⁸₆, the tripled tone) and on chords it cannot identify, such as 1-59.
  - It answers false for the major ⁶₃ (E4 G4 C5), the diminished ⁶₃, and the ⁶₄ alike. The ⁶₃ is the chord the book treats as consonant.
  - Its consumers (`pitch_collection.rb`, `pitch_speller`, `harmonic_context.rb`, `avoid_overlapping_voices.rb`) need checking before it changes.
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

### Sources

- Felix Salzer and Carl Schachter, *Counterpoint in Composition* (1969), pp. 25–38, "Three-Part Counterpoint, First Species", and p. 19, "Use of Tied Notes". Pages were confirmed on the rendered scan.
- A Markdown transcription of pp. 25–38, with every example (1-50 to 1-84) in ABC, is in `~/Documents/_music-study/counterpoint/` beside the scan: `Salzer-Schachter-pp25-38-three-part-first-species.md` and `Salzer-Schachter-pp25-38-examples.abc`. It stays out of this repository. Each chord in it was checked with head_music, and the only dissonances are the ones the text presents. Example 1-84d is the Fux–Mozart setting; in bars 8 and 9 the book prints Fux's own bass as small notes.
- Fux's three-voice first species in *Gradus* can serve as a second author's evidence, as evidence rather than oracle: a mark on a Fux line is a finding, not a rule change.
- `references/` has no three-part survey yet. If the plan writes one, it quotes only short passages with page numbers.

## Implementation Plan

[to be filled in by /stories plan]
