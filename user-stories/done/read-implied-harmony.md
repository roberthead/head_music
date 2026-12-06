<!--
metadata:
  created_at:   2026-11-29T17:20:09-08:00
  activated_at: 2026-12-04T15:19:28-08:00
  planned_at:   2026-12-04T16:17:36-08:00
  finished_at:  2026-12-04T19:21:02-08:00
  updated_at:   2026-12-06T11:57:23-08:00
-->

# Story: Read Implied Harmony

## Summary

AS a student whose two-voice counterpoint is graded as `eighteenth_century_counterpoint`
I WANT a dissonance judged essential or unessential by the chord my two lines imply, read in the key in force
SO THAT a chord tone reached by step is not marked as a fault, and a wrong note is never excused just because it was reached and left by leap

## Acceptance Criteria

### The reader

- A public class under `HeadMusic::Analysis` answers, for each beat of a two-voice flow, the chord implied there and which of the notes sounding in the beat are its chord tones. A beat is one of `Meter#beats_per_bar`
- The chord is named by its degree in the local key, with its quality and inversion: V7 in G major, ii6 in C major. The local key is the one `KeyFinder` finds with `home:` set to the notated key
- A chord that tonicizes a degree inside a bar is named as an applied chord: V7/V in C major
- The answer reads as a Roman numeral with its key, so that a consumer such as BardTheory can show a student the chords their lines imply
- Where the notes allow more than one chord and none stands out, it says so instead of choosing one. Each consumer then does what it does today: no mark is added or released on a guess
- Its chord vocabulary is the one `Guideline::ChordOutline` holds: the major, minor, and diminished triads, and the dominant, minor, half-diminished, and diminished seventh chords. The vocabulary moves to `Analysis` if the reader and the guideline share it
- For each of the fifteen whole inventions, the spec pins how many beats the reader names and how many it leaves ambiguous

### Checked against analyses made by others

- **Kennan, in the everyday suite.** Every example in Kennan that prints an analysis of two voices (Roman numerals beneath, nonharmonic tones circled, as Example 19 on p. 30 does) is rebuilt in ABC. The reader names its chords and its chord tones as he does, or the difference is named in the spec with his page
- **DCML, as an oracle.** A spec tagged with a new oracle in `spec/support/oracles.rb` reads the two-voice movements of the DCML English and French Suites from a local clone and compares the reader's chords with the annotators' by degree, quality, and inversion, beat by beat. Without the clone it skips, saying how to set it up
- The agreement with DCML is recorded in this story with the measuring commit. A sample of the disagreements is read and sorted into gaps in the reader and differences of reading
- Nothing from the DCML corpus is committed

### The consumers

- `EighteenthCenturyDissonanceTreatment` takes its essential intervals from the reader, in place of "each note reached and left by leap"
- An essential interval is still refused on a strong beat: the reader's chord explains a dissonance only off the strong beats
- Its marks on the fifteen inventions are counted before the change and after it. Every mark that disappears is read in the score and found to be a chord tone, and every mark that appears is read and named
- No example its guideline spec marks today becomes explained: an unresolved dissonance in a student's line stays marked, whatever chord could be built around it
- `AvoidParallelPerfectWithinBar` builds Kennan's Example 19 on p. 47 (Scarlatti, K. 377): consecutive fifths whose second is unessential "may therefore be used freely" and are not marked. A pair whose second fifth is essential is still marked
- Its three marks on Bach (No. 6 bar 30, No. 13 bar 13, No. 14 bar 2) are read again, and each is kept or released with its reason in the spec

### Close

- CHANGELOG entry under Unreleased

## Notes

Proposed on 2026-11-28 by the planners of [free-species-with-sequence-guide](../done/free-species-with-sequence-guide.md) and [eighteenth-century-two-voice-counterpoint-guide](../done/eighteenth-century-two-voice-counterpoint-guide.md), which both stopped at the same wall. Revised on 2026-12-04, after [eighteenth-century-background-craft](../done/eighteenth-century-background-craft.md) committed all fifteen inventions whole.

### Why it matters

Kennan's fourth principle is "The lines must imply a good harmonic succession" (p. 18), and his definition of the dissonance the guide grades rests on it: "An essential interval is one in which both notes belong to the harmony implied" (p. 30). The guide reads neither. It stands in for "belongs to the harmony" with a shape: off the strong beat, a fourth, a minor seventh, or a major second is essential when each of its notes is reached and left by leap. That is wrong in both directions:

- A chord tone in a stepwise line is marked. No. 1, bar 8, beat 4: C5 over D4, the seventh of the dominant of G. Each voice reaches its note by step, so neither is "reached and left by leap"; the upper then falls a third to A4 and the lower a fifth to G3.
- A wrong note is excused. Any fourth, minor seventh, or major second off the strong beat passes when both voices leap to it and from it, whatever the harmony.

### Measured on 2026-12-04, at `fc4dd6a6`

Scratch scripts over the fifteen committed inventions (No. 1 from `music_xml/bach_invention_01.head_music.musicxml`, the rest from `kern/bach_invention_NN.krn`), rerun in the review of this story. A beat's notes are every note of either voice that sounds during it. A beat is named when `Sonority#triad?` or `#seventh_chord?` is true of them. The reduction is crude: it drops a note that starts inside the beat and is reached and left by step.

| | Beats | Share |
| --- | ---: | ---: |
| All beats | 1677 | |
| Three or more pitch classes | 1500 | 89% |
| Named | 259 | 15% |
| Named after the crude reduction | 544 | 32% |
| Two or fewer pitch classes after the crude reduction | 664 | 40% |
| Named, and the beat before named too | 142 | |

The pieces differ widely: no beat of Nos. 1, 5, and 9 is named, and 78 of the 100 in No. 13 are. Two things follow:

- **The reduction is the work.** Most beats hold too many notes rather than too few. In No. 1, 84 of 88 beats hold three or more pitch classes, and none spells a chord.
- **The reader infers; it does not look up.** Two in five beats keep two pitch classes or fewer after the reduction. The reader weighs candidate chords by the key and the neighboring beats, as `KeyFinder` weighs keys, and says so when none stands out.

`EighteenthCenturyDissonanceTreatment` marks Bach 114 times in the fifteen inventions, upper and lower voice together. That is this story's before-count. Five of the marks are in No. 1, and the spec pins them (bar 8 in both voices, bar 21 in the upper). The background craft story left reading the other 109, in the fourteen other inventions, as "a story of its own". They are not a list to clear: many will be compound lines, pedal points, and ornaments the fixtures leave out, which a chord reader does not explain.

### What exists to build on

- `Analysis::KeyFinder` with `home:` and `regions`. `AvoidDoubledLeadingTone` calls it with `change_penalty: 0.5` and `window: 0` and reads one key for each bar
- `Guideline::ChordOutline`, which tests pitches against the eighteenth-century chord vocabulary, complete or not. Kennan's Example 20 (p. 13) asks that consecutive leaps "involve only notes that form a harmony acceptable in the style being used", and shows stacked fourths and fifths that do not
- `Guideline::DissonanceFigures` (passing, neighbor, escape, anticipation, double neighbor), `Guideline::Phrases`, and `Position#strength`
- `Analysis::Sonority` names complete chords only. Nothing in `lib` models a Roman numeral or a chord's degree in a key; BardTheory formats its own numerals in `PivotChordService`

### What else waits on it

Each is a follow-up, not this story's scope:

- `AvoidDoubledLeadingTone` misses the leading tone of a tonicization shorter than a bar.
- `OutlineChordsWithLeaps` judges a run of leaps three notes at a time, so C E G B D passes though the whole outlines a ninth chord.
- Harmonic sequences in `SequenceFinder`, such as a bass falling by fifths under a two-note model, which the melodic finder refuses. It needs chord roots over runs of spans, and its quality rests on a reader that only this story can measure.
- Progressions, harmonic rhythm, the six-four chord, and pedal points (Kennan pp. 24-27, 42).

The 7-6 suspension chain does not wait on this story: it is a pattern of intervals across both voices and needs no chord names.

### Decided on 2026-12-04

- **The reference analysis is Kennan and DCML.** Counting the beats the reader names measures how much it covers, not whether it is right: a reader that names every beat scores 100%. An analysis of invention bars by Claude was set aside, since Claude would write both the reader and its answers.
  - Kennan is the guide's source and prints exactly the reader's answer. Example 19 on p. 30 sets I, I6, IV, ii, V becoming V7, I6, and I beneath two voices and circles every nonharmonic tone. His analysed examples have not been counted. Example 19 is his own exercise, not Bach.
  - The DCML English and French Suites (`github.com/DCMLab/bach_en_fr_suites`) check the reader on Bach at scale, with expert Roman-numeral annotations. They are CC BY-NC-SA 4.0, which an MIT gem cannot ship, so they are an oracle against a local clone, as the `kern_corpus` chorales are. The scores are MuseScore 3.6.2 files, and the corpus also holds the notes (with spelled pitches) and the harmony labels as TSV, which may spare a conversion. Which movements count as two voices is chosen and listed while planning.
  - When in Rome was looked at and holds no inventions; its Bach keyboard music is the Well-Tempered Clavier.
- **Example 19 on p. 47 is a second consumer in this slice.** It asks the reader the dissonance guideline's question, whether a note is a chord tone, from the other side: there a note that is no chord tone releases a mark, where in the dissonance guideline a chord tone does. A second caller keeps the reader's answer from being shaped by one.
- **The reader names degrees.** Root, quality, and inversion are all this slice's two consumers need, but the degree in the local key is what everything after it needs: progressions, Kennan's cadence formulas (p. 27), harmonic sequences, and BardTheory showing the implied chords to a student. Both references label chords by degree, so the comparison needs no translation. Answering with root and quality alone would mean a second pass over the reader for every follow-up.
- **Applied chords are named as such.** `KeyFinder`, as `AvoidDoubledLeadingTone` calls it, reads one key for each bar, so a tonicization inside a bar (D7 to G in a bar of C major) is read in C. The reader names that chord V7/V, as DCML labels it, rather than a chromatic chord of C with no degree of its own; otherwise it would disagree with DCML wherever a key lasts less than a bar. Applied chords are also what `AvoidDoubledLeadingTone` needs to read the leading tone of a short tonicization.
- **The strong-beat refusal stays.** Since 2026-11-29 an essential interval is refused on a strong beat. Kennan says essential intervals "occur most often on the beat" (p. 30), but that sentence is mostly about consonances ("essential intervals are mainly consonant"), and his chart calls the dissonant ones infrequent. The reader decides essential intervals off the strong beats only; on a strong beat a dissonance is still explained by its resolution or not at all.

No decision is left open before planning.

### Adjusted while planning on 2026-12-04

Planning measured a prototype reader at `d6f44bf6` and read Kennan's pages and the DCML corpus. Eight things in the story changed with what it found:

- **The beat count is 1678, not 1677.** No. 3 opens with a pickup bar, which holds one beat. The table above stands as measured, without that beat.
- **Bar 8 of No. 1 was misdescribed.** Neither voice moves by step through its note; each steps in and leaps out. The sentence under "Why it matters" is corrected.
- **"Every example in Kennan that prints an analysis of two voices" is the list in the plan.** Kennan prints numerals under about thirty examples and fragments between pp. 21 and 71. Only four carry both numerals and circles (Ch. 3 Exx. 6 and 19, Ch. 4 Exx. 10 and 12). The spec builds every one with numerals, both voices, and a meter, and names each difference with his page. Label-only examples (N, P, S, App) print no chord and are left out.
- **The chord's notes alone do not make an interval essential.** A reader given two notes can build a chord around them: with no further test, three examples the guideline spec marks today became explained. Kennan's own conditions are the guard. A fourth is essential when "the implied harmony ... is felt to be in root position from the time the root is first heard in the bass" (p. 32). A second or seventh is essential "providing that the other members of the implied seventh chord precede or follow closely" (p. 44). With them, none of the 21 examples marked today is released.
- **One example the spec accepts today is wrong by Kennan.** "A major second between two broken chords" sets C E G over F A C: two triads on different roots, a ninth chord together, and no one chord of the vocabulary. It becomes a marked example, and a second or seventh inside one seventh chord of the vocabulary takes its place.
- **Marks appear on Bach as well as disappear.** The prototype released 25 of the 114 and added 15: notes that today's leap rule excuses and no chord explains. The criterion already asks that each be read and named.
- **The DCML comparison is two measures, and it is recorded, not required.** By degree, quality, and inversion in the reader's own key; and by root, quality, and bass in the annotators' key, which separates chord reading from key finding. The prototype agreed on root and triad for about 77% of beats when made to choose and about 85% of the beats it named. The spec pins a floor under the measured figure so a regression shows, and the story records the figure itself.
- **Example 19 on p. 47 releases fifths only.** Kennan's sentence is about "consecutive 5ths". Octaves and unisons are untouched.

### Measured when built, on 2026-12-04

The reader's constants were set in `e6c2a585`. The review's fixes then moved its figures a little, and every count below was rerun at `dd4797b5`.

**DCML, sixteen movements, 1842 beats.** 265 are counted apart: 6 before the first label, 16 under a pedal, 17 outside the vocabulary, and 226 in which the annotators change chord. Of the 1577 compared:

| | Beats | Share |
| --- | ---: | ---: |
| Named by the reader | 1295 | 82.1% of compared |
| Same root, quality, and bass | 962 | 74.3% of named |
| Same root and triad | 1093 | 84.4% of named |
| Same degree, quality, inversion, and applied degree, each in its own key | 588 | 45.4% of named |
| Made to choose: same root and triad | | 79.3% of compared |

The named beats whose numeral differs: 3 are the cadential six-four the annotators label V, 68 are a chord the annotators name inside a tonicized key, 306 are the same chord under another numeral, and 330 are another chord. The movements differ widely: the numeral agrees at 13.9% in the Gigue of BWV 813, where the key regions go wrong, and at 65% in the movements that stay in one key. The spec's floors are 0.81, 0.74, 0.84, and 0.45.

Tuning raised the share named from 69.6% to 81.5% and left the choice of chord where it was: made to choose, the reader had the annotators' triad at 79.6% before and 79.5% after. Among the named, the same triad fell from 86.9% to 84.8%. The review's fixes brought these to the figures in the table.

**A sample of 55 disagreements, read in the notes at `e6c2a585`: 25 gaps in the reader, 30 differences of reading.**

| Gap in the reader | Beats |
| --- | ---: |
| The key region is wrong | 10 |
| An accented nonharmonic tone on the beat is taken for a chord tone | 6 |
| The bass moves, and the reader takes its first note where the annotators hear the lowest or the last | 5 |
| A passing seventh is counted | 2 |
| A chord is named on two upper notes alone | 1 |
| A sounding seventh is not read, there being no tritone | 1 |

| Difference of reading | Beats |
| --- | ---: |
| The same chord, its numeral counted in another key | 17 |
| The cadential six-four, labelled V by convention | 4 |
| A seventh or an inversion figured differently | 4 |
| The annotators supply a root or a leading tone that does not sound | 3 |
| iv against ii65 | 1 |
| V7 with a flat ninth, reduced to its triad | 1 |

**Kennan, forty-seven examples and fragments.** The reader agrees with him at 205 of 284 beats: about two in three by the whole numeral, the rest by root under a chord he holds, or by root and quality where he prints no figure. The other 79 are pinned with his page: 19 are key readings (Ch. 5 Exx. 2 and 6, which modulate inside a short excerpt), 11 a dominant he names whose root does not sound, 10 one chord he holds through other notes, 7 too close to call, 7 gaps in the reader, 7 chords outside the vocabulary, 6 six-four readings, 6 another numeral for the same chord, 3 a seventh figured or not, and 3 a chord that changes inside the beat. In the four examples with circles, 100 of 113 notes are read as he marks them; the other 13 follow from their beat's chord.

**The inventions.** The reader names 1256 of 1678 beats and leaves 422 ambiguous. In No. 1, bar 1 reads I, I, I, and then is ambiguous; bar 2 reads V, V, V, V65; bar 8 reads V of G on every beat, and on beat 4 C5 and D4 are chord tones.

**The dissonance guideline's marks on the inventions: 114 before, 95 after.** 27 are gone, each on a beat the reader names and each read in the score as lying between chord tones. 8 are new, each on a named beat: six in the compound line of No. 8 (bars 20, 24, and 25, both voices), one over the dominant pedal of No. 7 (bar 16), and one in No. 12 (bar 16), where the reader takes V7 of IV for the tonic and marks a chord tone. Seven places where the reader is ambiguous are left to the leaps, as before. A second or seventh is essential only with its chord's third within two beats; one beat was not enough for bar 8 of No. 1. The three parallels on Bach are all kept. No row of the corpus snapshot moved.

**The unessential fifth.** The Scarlatti's second fifth falls on a beat the reader cannot name: V7, which lacks its B, or i64, which lacks its E. The plan released a pair only on a named beat, which would have left Kennan's own example marked. The pair is released when each of the two chords lacks one of the fifth's notes, since the fifth is then unessential whichever chord is right. It is released only off the strong beat and only when the foreign note goes on by step, as Kennan defines an unessential interval (p. 30). Without the strong-beat test, a fix to the reader in minor keys cost a third-species example in the corpus a true mark for parallel fifths into a downbeat.

**What the reader still gets wrong.** Key regions read by the bar are the largest source of error. It reads no suspensions and carries no root, so I6 can read as iii. It takes the first bass note of a beat. It weighs an accented passing tone as a chord tone. It names a dominant with no root sounding vii°. A lone pitch class is named as a chord. A pedal point misleads it: over a dominant pedal it reads iii6 and I64. The guideline cannot see a compound line, which is what the six new marks in No. 8 are. And the strong-beat refusal marks Kennan's own Example 13b (p. 44), whose seventh he prints on a first beat.

**After the story, on 2026-12-05.** Two of those faults were tried.

- Suspensions are now read. A note held into a beat against a dissonance struck there, which then steps down to a consonance, counts as the note it resolves to. In Invention No. 6 the seventh chords the reader made of its suspension chains (ii7, vi42, vi7) became the triads under them (vii°6, V, IV6), and in Kennan's Ch. 3 Ex. 6 the six notes of bar 2 beat 4 are now judged as he circles them (106 of 113). Kennan stays at 205 of 284 beats, DCML at 82.1% named with the same triad at 84.3%, the inventions name 1253 of 1678, and no dissonance mark on the inventions moved.
- The two references disagree about the figure itself. The rule fires in three DCML beats, and in each the annotators name a seventh chord (V2, iv7/v, V7/VII) where Kennan reads the same shape as a suspension. Two of the three agreed with them before.
- A held note that steps down to another dissonance is not a suspension (Kennan's Ex. 19, p. 30, bar 2: G under A is the root, and A passes). Upward resolution was tried and left out: it fired once in DCML, wrongly, and never in Kennan, whose Ex. 15 (p. 67) holds a consonant fifth.
- Carrying a root heard in the beat before was tried and left out. Forgiving the absent root made 52 more DCML beats ambiguous and took the forced triad from 79.2% to 78.2%; five agreeing Kennan beats became ambiguous for five gained. With a credit added it fell further (76.5%, 74.2%). I6 can still read as iii.

**On 2026-12-06.** The misreading in Invention No. 12, bar 16, is mended. G natural sounds for two sixteenths over A, C sharp, and E, too little to outweigh what an applied chord costs, so the reader named I and the guideline marked a chord tone. A note outside the key now costs a chord that leaves it out 1.5 times its weight more (Kennan, p. 55). The beat reads V7/IV, the mark is gone, and no mark is new: 94 on the inventions. DCML names 1306 beats (82.8%), 1101 with the annotators' triad (84.3%); the forced triad is 79.2%; the inventions name 1271. The same numeral holds at 587 beats, now 44.9% of more named, so its floor in the oracle spec went from 0.45 to 0.44. The cost alone named chords outside the vocabulary by whatever applied chord held their one chromatic note: the Neapolitan's B flat over D became V7/VI, and Kennan's augmented sixth (p. 57) V/V. So an applied chord now needs two of its notes sounding, and both are unnamed again.

**The strong-beat refusal, on 2026-12-06.** The guideline no longer refuses an essential second or seventh on a strong beat. Kennan names a weak beat for the fourth alone (p. 32); for the second and seventh his one condition is that the chord's other members stand close, and Example 13b prints the seventh on a first beat (p. 44). The fourth is still refused there, and so is any interval on a beat the reader cannot name. Two sevenths moving on in parallel stay a fault though the reader names both chords. One mark went, the dominant seventh on the downbeat of Invention No. 4, bar 31: 93 on the inventions, and the corpus snapshot did not move.

## Implementation Plan

The reader is `HeadMusic::Analysis::HarmonyReader`: for each beat it weighs the chords of the vocabulary in the local key against the notes sounding, finds the best path through the beats as `KeyFinder` does through the bars, and answers an `ImpliedHarmony` holding a `RomanNumeral`, the beat's chord tones, and whether a rival chord stands too close to call. The two guidelines then ask it one question each. A prototype, measured against DCML and the inventions, is the starting point; its scripts are in the planning scratch folder and are ported, not kept.

### Model

All under `lib/head_music/analysis/`, split as `KeyFinder`/`KeyRegion` and `SequenceFinder`/`Sequence` are.

- **`ChordVocabulary`** (`chord_vocabulary.rb`), moved from `Style::Guideline::ChordOutline`, which is unreleased. `QUALITIES` names the seven sonorities; `.chords` is the 84 roots and qualities as pitch-class sets; `.include?(pitches)` is today's `ChordOutline#chord?`. `OutlineChordsWithLeaps` calls it, and `style/guideline/chord_outline.rb` and its spec move.
- **`RomanNumeral`** (`roman_numeral.rb`), a value: `degree` (1-7), `quality` (a `ChordVocabulary` identifier), `inversion` (0-3), `applied_to` (nil, or the numeral of the degree tonicized), `key` (a `Rudiment::Key`). It lives in `Analysis` because it is a reading and needs `Sonority`, which loads after `Rudiment`.
  - `#numeral`: `V7`, `ii6`, `V65/V`, `vii°7`, `iiø43`. Case shows quality, `°` diminished, `ø` half-diminished. Figures are none, `6`, `64` and `7`, `65`, `43`, `42`.
  - `#to_s`: `V7 in G major`. Also `#applied?`, `#seventh?`, `#root_spelling`, `#pitch_classes`.
  - In minor the degree is the root's letter degree: `VII` is the subtonic triad and `vii°` the leading-tone triad, told apart by quality. `V` and `V7` are major by the raised leading tone.
  - It is not `Named`. The numeral is the same in every language, and `Key#name` is English in every locale today.
- **`ImpliedHarmony`** (`implied_harmony.rb`), one beat's answer: `position`, `chord` (a `RomanNumeral`, or nil when nothing sounds), `rival`, `margin`, `notes`. `#named?`, `#ambiguous?`, `#silent?`, `#chord_tones`, `#chord_tone?(note)`, `#to_s`. When ambiguous, `chord` still holds the leader and `rival` the other, so a consumer can show both; the guidelines test `named?`.
- **`HarmonyReader`** (`harmony_reader.rb`): `new(flow, home: nil)`, `#harmonies`, `#at(position)`, `#key_regions`. `home:` defaults to the key the signature is written for, derived in one place shared with `AvoidDoubledLeadingTone#home_key`. Its helpers, each small, are in `harmony_reader/`:
  - `beats.rb`: the beat spans, from `flow.meter_at(bar)` and the bar starts, never from beat numbers. 3/8 has three beats, 6/8 two, 9/8 three.
  - `evidence.rb`: each beat's weight by pitch class, and its bass.
  - `candidates.rb`: the vocabulary in a key, the applied chords, and the tuning constants in one frozen table.
  - `chord_path.rb`: the best path through the beats, both ways, modelled on `key_finder/key_path.rb`.
  - `namer.rb`: root, quality, and bass to a `RomanNumeral`.

Data model changes: none in `Content`. Three new public classes in `Analysis`, and `ChordOutline` moves.

### The inference, as the prototype measured it

1. **Local key.** `KeyFinder.new(flow, home:, change_penalty: 0.5, window: 0).regions`, one key for each bar.
2. **Candidates.** The 84 chords, masked to the beat's key. In major: I IV V V7; then ii vi vii° ii7 viiø7; then iii vi7 iii7 vii°7. In minor: i iv V V7; then ii° VI III vii° iiø7 vii°7; then VII v IV iv7 i7 v7. Then V, V7, vii°, and vii°7 of each major or minor degree. A mask did better than a penalty: with a scale prior alone the prototype chose A♭ diminished in C minor.
3. **Note weight.** Its share of the beat, more if it sounds at the beat's start, more if it lasts the beat or is reached and left by leap, less if it steps through.
4. **Score.** Weight matched, less weight unmatched, less for chord members not sounding, less for the candidate's rank. A seventh chord needs its seventh sounding. A bonus when the lower voice's note on the beat is the root, given to the lower voice only: Kennan, "the bottom voice in two-voice counterpoint tends to sound like a real bass" (p. 25).
5. **Path.** Moving to another root costs more off the strong beats than on them; chords on one root are free.
6. **Ambiguity.** The margin between the best chord and the best on another root or triad. Below the threshold the beat is ambiguous. V against V7 is not ambiguity.
7. **Name.** A diatonic chord takes its degree. Otherwise it is applied to the degree whose root the next different chord has. The inversion is the lower voice's lowest chord tone on the beat.

Measured at `d6f44bf6`, with the scripts in the planning scratch folder:

| | |
| --- | --- |
| Inventions: beats named | 985 of 1678 (59%) |
| No. 1 bar 1 | I, I6, I, then ambiguous |
| No. 1 bar 8 | V of G on every beat; beat 4 is V42, and C5 and D4 are chord tones |
| DCML, fourteen movements, annotators' key: same root and triad, made to choose | 77% |
| DCML: beats named at the threshold | 68% |
| DCML: of the named, same root and quality | 82% |
| Dissonance marks on the inventions, today | 114 |
| With the reader and Kennan's conditions | 104 (25 gone, 15 new) |
| The three Bach parallels | all kept |

Known wrong in the prototype, to be met in step 3: beat 4 of No. 1 bars 1 and 2 is ambiguous where I and V7 are meant; a passing sixteenth is enough to make a chord a seventh; a beat with the lower voice silent takes its inversion from the upper; and a late key region (No. 1 bars 9-10 in D minor) passes straight through.

### Steps

0. **Capture before any edit.** Copy `spec/fixtures/style/corpus_fitness.json` aside. Save the 114 marks and the three parallels by position. Record the commit.
1. **The contract, in one commit.**
   - `ChordVocabulary`, with `spec/head_music/analysis/chord_vocabulary_spec.rb` moved from the `ChordOutline` spec; `OutlineChordsWithLeaps` repointed; the old file and its require gone. A corpus capture shows no row moved.
   - `RomanNumeral` and `spec/head_music/analysis/roman_numeral_spec.rb`: each quality in each inversion, `VII` against `vii°` in minor, applied forms, `to_s`.
   - `ImpliedHarmony` and its spec.
   - `HarmonyReader` with its signatures settled, and the requires in `lib/head_music.rb` after `key_finder/key_path`.
2. **In parallel, on separate files, from the contract commit.**
   - **Reader.** `harmony_reader/*.rb` ported from the prototype, with specs under `spec/head_music/analysis/harmony_reader/`. Small ABC examples, each failing alone when its clause is removed: a seventh needs its seventh, the bass bonus is the lower voice's, the beats of 3/8, 6/8, and 9/8, a silent beat, two chords that tie. A call-counting spec pins that the path is linear in the beats.
   - **DCML oracle.** `spec/support/dcml_corpus.rb` builds a two-voice flow from a movement's `notes` and `measures` TSVs and reads its labels from `harmonies`, keyed by `mc`, with first endings dropped. `Oracles::ALL` gains `dcml_corpus`, set by `DCML_CORPUS`. `spec/head_music/analysis/harmony_reader_dcml_spec.rb` compares beat by beat. The movements are the sixteen in which no more than two notes ever sound: BWV 807 Gigue; 808 Gavotte I; 809 Menuett I; 810 Passepied I; 813 Air, Menuett, and Gigue; 814 Menuett and Gigue; 815 Air and Menuett; 816 Bourrée; 817 Allemande, Polonaise, Bourrée, and Gigue. The annotation for a beat is the label in force at its start. Beats with a label change inside, under a pedal, or outside the vocabulary (major sevenths, the Neapolitan) are counted in rows of their own. `V(64)` against the reader's `I64` is a named difference.
   - **Kennan.** `spec/head_music/analysis/harmony_reader_kennan_spec.rb`, one context for each example with its page, in ABC, from the transcriptions made while planning: Ch. 3 Exx. 6, 11, 12, 13, 16, 19, 21, 22; Ch. 4 Exx. 2, 10, 12, 13; Ch. 5 Exx. 2, 4, 5, 6, 11, 12, 13, 14, 15; Ch. 6 Exx. 15 and 24; and the Scarlatti of p. 47. The four with circles also pin the chord tones. Flagged readings (Ch. 3 Ex. 16e, Ch. 5 Exx. 2 and 6) are checked on the page image first; Ch. 5 Ex. 5 takes its notes from the Invention No. 6 fixture.
3. **Tune, by one hand.** With Kennan and DCML both running, settle the constants and the threshold. Record the measuring commit beside them, as `AvoidDoubledLeadingTone::REGION_CHANGE_PENALTY` does. Then write `spec/head_music/analysis/harmony_reader_inventions_spec.rb`: named and ambiguous for each of the fifteen, No. 1 bars 1-2, and bar 8 beat 4.
4. **The consumers, on separate files.**
   - `style/guideline/essential_interval.rb` holds the test: the beat is named, both notes are its chord tones, and Kennan's condition for the interval holds. `EighteenthCenturyDissonanceTreatment#essential_interval?` keeps the strong-beat refusal and the interval table and asks it; `leapt_to_and_from?` and `beyond_repetition` go. Its spec's "essential intervals" examples are re-read one by one, and the `unexplained` table and comments in `guide_eighteenth_century_inventions_spec.rb` follow.
   - `AvoidParallelPerfectWithinBar` drops a pair of fifths when the second's beat is named and one of its notes is no chord tone. Its spec gains the Scarlatti and a twin whose second fifth is essential, and the reasons for keeping the three marks on Bach.
5. **Read what moved.** Count the marks on the inventions again and read every one gone and every one new in the score. Run `bundle exec rake style:snapshot_corpus_fitness`, once for each consumer, and read the moved rows.
6. **Close.** CHANGELOG under Unreleased, written from the diff. The DCML figures and a sorted sample of disagreements into this story, with the measuring commit. `bundle exec rake validate`, then `rake spec` for coverage.

### Tests

- `chord_vocabulary_spec`, `roman_numeral_spec`, `implied_harmony_spec`, and the reader's helper specs: unit level.
- `harmony_reader_kennan_spec`: everyday suite, the reader against a printed analysis.
- `harmony_reader_inventions_spec`: pins coverage on Bach.
- `harmony_reader_dcml_spec`: the oracle, skipped without `DCML_CORPUS`.
- The two guideline specs and `guide_eighteenth_century_inventions_spec`: the consumers and their marks on Bach.
- `spec/fixtures/style/corpus_fitness.json`: regenerated and read.

### Risks and open questions

- **The reader is right about four beats in five.** The guidelines act only on named beats and only under Kennan's conditions, so a wrong chord mostly leaves a mark where it was. The cost of that caution is marks that stay on chord tones the reader was unsure of.
- **Fragments.** Many of Kennan's examples are three beats long, with no neighbors for the path to lean on. Expect named differences there, each with its page.
- **Chords outside the vocabulary.** Kennan's Chapter 5 examples print a Neapolitan and an Italian sixth, and DCML has major sevenths. The reader should be ambiguous on them, not name the nearest triad; the specs pin which it does.
- **Key regions are read by the bar.** A region that starts a bar late names its chords in the wrong key. Applied chords cover a tonicization inside a bar; a late modulation they do not.
- **Tuned on dances, used on inventions.** The DCML movements are suite dances. Kennan's examples and the pinned bars of No. 1 are the only check on invention texture.
- **RubyCritic.** The prototype's reader is one long class. The helpers above keep each file small, and the guard goes in its own class because the dissonance guideline is already 155 lines.
- **Cost.** The reader takes about 0.04 s of CPU for an invention, against 0.3 s for the dissonance guideline on one voice. Each analyzer builds its own, as the key finder is built today; no cache is kept on the flow.

## Review

2026-12-04. Three agents read the branch independently at `596de6bb`: one against the criteria with the figures rerun, one on the music theory and every Kennan citation, one on the code. Each finding below was reproduced before it was fixed, and the fixes run through `dd4797b5`, where `rake validate` and `rake spec` both pass and the DCML oracle is green. The working tree was clean.

### Criteria

| Criterion | Verdict | Evidence |
| --- | --- | --- |
| A public class answers each beat's chord and its chord tones | ✅ | `lib/head_music/analysis/harmony_reader.rb`, `implied_harmony.rb`; 3/8, 6/8, and 9/8 pinned in `harmony_reader_spec.rb` |
| Named by degree, quality, and inversion in the `KeyFinder` key with `home:` | ✅ | `harmony_reader/namer.rb`, `roman_numeral.rb`; 3,660 numerals over 30 keys probed, none wrong |
| A tonicizing chord is named as applied | ✅ | `harmony_reader_spec.rb`, V7/V in C major |
| Reads as a Roman numeral with its key | ✅ | `RomanNumeral#to_s`, `ImpliedHarmony#to_s` |
| Says so when ambiguous; no mark added or released on a guess | ✅ as amended | The dissonance guideline falls back to the leaps. The fifths are released on an ambiguous beat only when each chord lacks a note; see "The unessential fifth" |
| The vocabulary is `ChordOutline`'s, moved to `Analysis` | ✅ | `chord_vocabulary.rb`; equal to the old class over 24,096 pitch sets |
| The spec pins named and ambiguous beats for each invention | ✅ | `harmony_reader_inventions_spec.rb` |
| Kennan, in the everyday suite | ✅ | `spec/support/kennan_examples.rb`, 47 examples; 205 of 284 beats agree and 79 are named with his page. The transcriptions were read against the page images by the agent that wrote them, and not again in review |
| DCML, as an oracle that skips with its setup | ✅ as amended | `harmony_reader_dcml_spec.rb`, `spec/support/dcml_corpus/`; two measures, with floors |
| Agreement recorded with its commit; a sample sorted | ✅ | "Measured when built". The sample of 55 is one reader's judgment |
| Nothing from DCML is committed | ✅ | The support code holds file stems, five key names, and counts |
| The dissonance guideline takes its essential intervals from the reader | ✅ | `style/guideline/essential_interval.rb` |
| An essential interval is still refused on a strong beat | ✅ | Pinned in the guideline spec; it marks Kennan's Example 13b, recorded as a limit |
| Marks counted before and after, each one gone or new read and named | ✅ | 114 and 95; 27 gone and 8 new, pinned by position in `guide_eighteenth_century_inventions_spec.rb`, with reasons by group. The theory reviewer read all 35 again and agreed on each |
| No example marked today becomes explained | ✅ | The spec as it stood before the story, run against the new code, fails only the example the story chose to reverse |
| Scarlatti's fifths are not marked; an essential pair still is | ✅ | `avoid_parallel_perfect_within_bar_spec.rb` |
| The three marks on Bach are kept or released with reasons | ✅ | All kept, reasons in `guide_eighteenth_century_inventions_spec.rb` |
| CHANGELOG entry | ✅ | Unreleased; nothing is breaking, since every class changed is unreleased |

### Found and fixed

- **An inverted diminished seventh was named on its bass note.** B D F A♭ over A♭ in C major read `vii°7/vi`, with its root spelled G♯. A chord is now read only where the notes sounding spell it (`78bbe306`).
- **The bass was held through silence.** After a bar of rests, an upper voice alone still read I6 (`16857a22`).
- **In minor, the raised sixth lit an applied chord.** A passing F♯ in A minor read vii° of VII. It is now the key's own note (`767bc250`).
- **The guard for the fourth was quadratic** in the length of a held chord. It is one pass, pinned by a call-counting spec, and it no longer reaches into the reader's beats (`308a39a7`).
- **A seventh with no third anywhere was excused.** An essential second or seventh now needs its chord's third within two beats (`3aeaddd8`).
- **The unessential fifth was too easily granted.** See "The unessential fifth" (`dd4797b5`).
- **`RomanNumeral` accepted an applied target no key can lean on,** such as ii in minor (`e9464438`).
- **Two citations were wrong.** Example 20 on p. 13 does not name the major seventh chord, and one quotation of p. 32 dropped a word (`7d20e493`, `3aeaddd8`).
- **Smaller things:** `home:` given as a name failed late; the leading tone was spelled in two places; the tuning comment cited the wrong commit; the essential-interval table had no example that failed without it; the invention marks were assessed four times over; three sentences of the CHANGELOG were stale or impossible.

### Left as it is

- The reader's known faults, listed under "What the reader still gets wrong". None is new to the review except the lone pitch class, the pedal point, and Example 13b.
- `271f37f8` took the corpus snapshot again after the minor-key fix, and `dd4797b5` restored it. Both are in the history.
- `Voice::MelodicLine#note_at` is a linear scan, so the dissonance guideline is superlinear outside the new guard. It predates this branch.
- RubyCritic stands at 83.03 against a minimum of 83.0.

## Learnings

- **Measure coverage and correctness apart when tuning a reader that may decline.** Tuning raised the beats named on DCML from 70% to 82% and left the forced choice of chord at 79.5%. The named share alone would have read as a better reader. Report "made to choose" beside "named", and precision among the named, at every step.
- **The corpus snapshot caught what no spec did, and re-taking it is not a fix.** A change to the reader in minor keys removed a true mark for parallel fifths from a third-species example, by way of the new unessential-fifth release. Only `corpus_fitness.json` moved. The agent took the snapshot again to get `rake validate` green and flagged it; the fix was to tighten the release. A reader shared by guidelines moves grades far from the code being edited, so diff the snapshot after every reader change, not only after guideline changes.
- **A chord built from the two notes in question explains anything.** With no further test, the prototype released three examples the guideline spec marked. Kennan's own conditions (the root already in the bass for a fourth, p. 32; the chord's third nearby for a seventh, pp. 22 and 44) were the guard, and each had to be measured: one beat's reach for the third re-marked bar 8 of No. 1, two did not.
- **Run the spec as it stood before the story against the new code.** It answered "no example marked today becomes explained" in one command, and showed the two examples that had been shaped to the old leap rule.
- **A paraphrase in story notes becomes a citation in a spec.** "Kennan's Example 20 rules out the major seventh chord" sat in the story before planning and reached a spec comment; the example is melodic and names no such chord. The quotations collected from the page images were all right; the one taken on trust was not.
- **Several agents can share one working tree** when their files do not overlap, they run only their own specs, and none of them runs a git command. That avoided worktrees and their sandbox trouble for the reader, the DCML oracle, and the Kennan spec. The coordinator commits.
- **Subagents here cannot write their report to the scratchpad.** Two were refused. A long transcription came back only in the agent's message, and had to be written out by the coordinator before the context moved on.
- **Agents asked to use Edit and Write still reached for scripted replacements,** four of them, and each said so. Their diffs were clean, but the instruction alone does not hold.
- **RubyCritic's minimum left 0.01 to 0.04 of room throughout.** The reader is fifteen small files because of it, and two fixes had to move code into a new class to keep a file from a D. Check the score before planning a story that adds a subsystem.
- **DCML's TSVs have traps:** index by `mc`, never `mn`; `bass_note` is the written bass, so a suspension, not the chord member; `globalkey` `b` is B minor; the cadential six-four is `V(64)`; and a chord inside a tonicized key is `I/III`, which a reader that names keys by the bar will call by another numeral. Numeral agreement (45%) says more about key reading than about chords.
- **Kennan prints numerals under about thirty examples but circles nonharmonic tones in four.** A criterion that named "Example 19 on p. 30" as typical described the rarest kind. Count the examples of each kind before writing a criterion around one.
