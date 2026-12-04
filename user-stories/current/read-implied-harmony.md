<!--
metadata:
  created_at:   2026-11-29T17:20:09-08:00
  activated_at: 2026-12-04T15:19:28-08:00
  planned_at:
  finished_at:
  updated_at:   2026-12-04T15:30:47-08:00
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

- A chord tone in a stepwise line is marked. No. 1, bar 8, beat 4: C5 over D4, the seventh of the dominant of G, with both voices moving by step.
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
- `Guideline::ChordOutline`, which tests pitches against the eighteenth-century chord vocabulary, complete or not. Kennan's Example 20 rules out the major seventh chord and stacked fourths and fifths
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

## Implementation Plan

[to be filled in by /stories plan]
