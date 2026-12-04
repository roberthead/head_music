<!--
metadata:
  created_at:   2026-11-29T17:20:09-08:00
  activated_at: 2026-12-02T15:46:22-08:00
  planned_at:   2026-12-03T13:46:11-08:00
  finished_at:
  updated_at:   2026-12-03T17:08:28-08:00
-->

# Story: Eighteenth-Century Background Craft

## Summary

AS a student writing two-voice counterpoint in eighteenth-century style
I WANT the guide to notice poor craft as well as wrong notes
SO THAT a line with an augmented second, leaps one way that outline no chord, or two large leaps one way is faulted for each

## Acceptance Criteria

### Secondary items

Each has a page in Kennan and is measured on the fifteen inventions before it is adopted:

- The exceptions Kennan states are built first, and the item is judged on the marks that remain.
- Every remaining mark is read in the score. It is either a gap in the rule's definition, closed with a source, or a departure of Bach's.
- An item whose departures can be named is on by default, each departure pinned in the spec with its bar and a sentence. A mark on Bach is a finding and no veto.
- An item whose departures are an idiom, the same shape in several inventions or built into a subject, is behind an option that is off by default.
- An item that marks Bach throughout, where no option would make sense, is left out.
- An item with more than twelve remaining marks goes to Rob before it is adopted.

- Direct fifths and octaves, with the cadence excepted (p. 20). The species item marks the leading tone over 5 to 1 in the bass, which this guide requires.
- Parallel fifths and octaves inside the bar (pp. 47, 64)
- A halt in both voices at once (pp. 17, 28, 76), with the final cadence excepted. The rule is on p. 76: "Ordinarily a cessation of motion in both voices at the same time gives a static and undesirable effect", with "an occasional brief slackening" allowed. At a cadence inside the piece "at least one of the voices keeps the rhythm going" (p. 28). Fourteen of the fifteen inventions never pause more than a beat.
- The doubled leading tone on a strong beat (p. 23), read from the key in force in the bar, with the doubling that both voices step through in contrary motion excepted. Read from the piece's key it marked No. 6 bar 32 and No. 12 bar 9, both where the music has left the home key; the key finder, told the home key, reads those regions and the item marks nothing in the fifteen inventions (see Implementation Notes). A doubling on a weak beat reached by leap is measured while building.
- Two large leaps in one direction (p. 14). None in the inventions.
- The melodic augmented second (p. 12)
- Consecutive leaps in one direction that outline no chord (p. 13). The fixtures in the repository hold 57 such pairs, and every one outlines a triad, a diminished triad, or part of a seventh chord.

### All of it

- A line with an augmented second, a pair of leaps one way that outlines no chord, and two large leaps one way is faulted for each of the three
- No pinned Bach reading changes without the change being named in the spec
- Strings follow the `TAUGHT_LEAF_GUIDES` rule: secondary items render in English until [translate-shared-guide-text](translate-shared-guide-text.md)
- CHANGELOG entry under Unreleased

## Notes

Proposed on 2026-11-28 by the planner and the reviewer of [eighteenth-century-two-voice-counterpoint-guide](../done/eighteenth-century-two-voice-counterpoint-guide.md).

### Why it matters

The melody leaf holds `AllowEighteenthCenturyRhythmicValues` and `EndOnTonic` and nothing else. Neither leaf inherits the species cores, because every `MELODIC_CORE` item marks Bach. The reviewer's advice was to land this before a release note presents the guide as complete.

### Left out on purpose

`AvoidCrossingVoices`: Bach crosses in five of the fifteen inventions, and Kennan's only words on it are an exercise direction (p. 37).

### Known gap

A line that zigzags in fifths and sevenths still grades 1.0, since each leap turns back and nothing is outlined. The one item that would catch it, the stepwise proportion, marks the arpeggiated subject of Invention 10. Accepted on 2026-12-03.

### Already done

The dissonance tightenings the reviewer proposed were settled on 2026-11-29. A dissonance stepping into a phrase-final tritone is unresolved, and essential intervals are refused on strong beats. Refusing an essential interval at the edge of a phrase was measured and dropped: it marks Bach seven times, once in the final cadence of Invention 10.

### Measuring

The earlier measurements read Humdrum encodings of the fifteen inventions from a session scratchpad; none is in the repository.

Decided on 2026-12-03: all fifteen inventions are committed whole as fixtures, so that the counts are pinned in the everyday suite. The eleven that Mutopia marks Public Domain are built from its text; Nos. 6, 9, and 12 are transcribed independently from the Bach-Gesellschaft score; every one is checked note for note against Mutopia and Humdrum. The six excerpts stay. What was found that day:

- The Humdrum encodings (`github.com/humdrum-tools/inventions`, `kern/invenNN.krn`) say "Copyright 1994, David Huron. Rights to all derivative electronic formats reserved", so they are a check and never a fixture. The gem's kern reader parses all fifteen as they are.
- Mutopia marks eleven Public Domain (Allen Garvin: Nos. 2, 3, 4, 5, 7, 8, 10, 11, 13, 14, 15) and four Creative Commons Attribution-ShareAlike 3.0 (jeff covey: Nos. 1, 6, 9, 12). No. 1 in the repository is the gem's own transcription.
- The gem's LilyPond reader refuses all fifteen Mutopia files (2.11 syntax, variable assignments). After `convert-ly`, LilyPond 2.26 compiles fourteen of them; No. 3 fails.

## Implementation Plan

Seven new guidelines, each a secondary item of one eighteenth-century leaf, built on fourteen new whole-invention fixtures. The closest pattern is the last story's: a guideline class with Kennan's sentence in its comment, a clause-by-clause guideline spec in ABC, and its Bach reading pinned in `spec/head_music/style/guide_eighteenth_century_inventions_spec.rb`. Build the fixtures first, then one guideline per commit, each with its own corpus capture.

### Measured while planning (2026-12-03)

Scratch scripts over the Humdrum encodings of the fifteen inventions (8,231 melodic intervals), at commit `1e974c03`. The definitions come from Kennan's music examples, read from the page images at `https://archive.org/download/KentKennanCounterpoint/page/n{page + 7}_w1000.jpg`; the text scan drops the examples. Every count is to be reproduced on the committed fixtures in step 2 before a guideline is written.

| Item | Definition measured | Marks on Bach |
| --- | --- | --- |
| Augmented second | bare | 13, in Nos. 9 and 13 |
| Augmented second | not inside a diminished seventh outline (four consecutive notes holding the pair, three or more pitch classes of one diminished seventh chord) | 0 |
| Two large leaps one way | a sixth or more each, as Example 21 a to c | 0 |
| Leaps one way outlining no chord | triads, dominant and diminished sevenths only | 14 of 535 pairs |
| The same | adding minor and half-diminished sevenths, and excepting a third note that then steps (p. 14) | 3: No. 2 bar 20, No. 8 bar 15, No. 11 bar 13 |
| Parallel fifths and octaves | successive attacks, both voices moving | 0 |
| The same | successive attacks struck together, a beat apart or less, with notes between (Example 17 a, b, e, f) | 2: No. 6 bars 30-31, No. 13 bar 13 |
| The same | an interval off the beat and the next beat's, one attack between (p. 64) | 1: No. 14 bar 2 |
| Direct fifths and octaves | every arrival, Example 4d excepted | about 95 |
| The same | arrivals on any beat | 19 |
| The same | arrivals on a strong beat | 7, in Nos. 1, 3, 4, 10, 11 |
| Halt | more than one beat with no attack in either voice | 1: No. 3 bar 58 |
| Doubled leading tone | strong beat, the piece's key | 2: No. 6 bar 32, No. 12 bar 9 |

Example 4d, the direct octave Kennan calls good, is the upper voice stepping while the lower leaps a fourth or fifth; it accounts for eight strong-beat arrivals, the final cadences among them. Example 20 rules out C-F-B♭, C-E-D, C-F-E, and C-G-D, so the major seventh chord and stacked fourths and fifths are not "a harmony acceptable in the style".

### Decided with the plan (2026-12-03)

- Direct fifths and octaves are marked on strong beats only. On every beat the item marks Bach 19 times, past the limit of twelve.
- The chord vocabulary for consecutive leaps holds the minor and half-diminished seventh chords beside the triads and the dominant and diminished sevenths.
- The fourteen new whole inventions pin the seven new items only. Reading the dissonance and rhythm marks of fourteen more inventions is a story of its own.

### Steps

1. **Fixtures for Nos. 2 to 15.** `spec/fixtures/notation/kern/bach_invention_NN.krn`, written by the gem's kern writer, notes, rests, and ties only, as the six excerpts are. No. 1 stays `music_xml/bach_invention_01.head_music.musicxml`.
   - Eleven from Mutopia (Nos. 2, 3, 4, 5, 7, 8, 10, 11, 13, 14, 15). In scratch: `convert-ly` each file, compile it with LilyPond 2.26 under an engraver that prints each note's staff, moment, note name, alteration, octave, and duration, and each tie and rest (probed on Nos. 2 and 4: 656 and 454 note events, exit 0). Turn the dump into ABC, then `HeadMusic::Notation::ABC.parse(abc).to_kern`. No. 3 does not compile after `convert-ly` and needs its error fixed by hand first. Grace notes are left out; a chord is read by its top pitch, as the close of No. 8 already is.
   - Three by hand (Nos. 6, 9, 12), transcribed into ABC from the Bach-Gesellschaft score. Find the scan through the Wikimedia Commons API; IMSLP is gated.
   - Check every fixture note for note (position, spelled pitch, duration, both voices) against the gem's parse of the Humdrum file and against the Mutopia dump. Resolve each difference in the score. Humdrum and the two share-alike Mutopia files stay in scratch.
   - Add `spec/head_music/notation/kern_invention_fixtures_spec.rb`: each fixture parses to two voices, with its key, meter, note counts, and last position, and the header says where each text came from and how it was checked. Check that the six excerpts equal the same bars of the wholes.
   - Commit the eleven, then the three.
2. **Reproduce the table on the fixtures.** Rerun the scratch measurements against the fifteen committed files and record any count that differs from the Humdrum figures above before going on.
3. **`Style::Guidelines::AvoidAugmentedSeconds`** (melody leaf; p. 12). Marks a melodic augmented second unless it lies inside a diminished seventh outline. Reads each phrase through `Guideline::Phrases`, so nothing reaches across a rest. Strong.
4. **`Style::Guidelines::AvoidConsecutiveLargeLeaps`** (melody leaf; p. 14). Marks two leaps of a sixth or more in one direction. A class of its own: `LargeLeaps` with `maximum_consecutive_leaps:` ignores direction and brings its recovery marks, which mark Bach sixteen times in the fixtures. Strong.
5. **`Style::Guidelines::OutlineChordsWithLeaps`** (melody leaf; pp. 13-14). Marks two consecutive leaps in one direction whose three notes belong to no major, minor, or diminished triad and no dominant, diminished, half-diminished, or minor seventh chord, unless the third note then moves by step. Probe `Analysis::Sonority` and `PitchCollection#consonant_triad?` for the chord test first; if neither names an incomplete seventh chord, test the pitch classes against the seven chord shapes in a small class under `lib/head_music/style/guideline/`. Strong. Three Bach marks to read and pin.
6. **`Style::Guidelines::AvoidParallelPerfectWithinBar`** (harmony leaf; pp. 46-47, 64). Subclasses `NoParallelPerfect` and supplies `interval_pairs`: successive attacks with both voices moving; successive attacks struck together a beat apart or less; and an interval off the beat with the next beat's, one attack between. A pair of downbeats is left to `NoParallelPerfectOnDownbeats`, so nothing is marked twice. Strong. Three Bach marks to read and pin; if one is Kennan's "second of the two is unessential" (p. 47), build that exception.
7. **`Style::Guidelines::AvoidDirectPerfectConsonances`** (harmony leaf; p. 20). Marks similar motion in both voices into a unison, fifth, or octave on a strong beat, unless the upper voice steps and the lower leaps a fourth or fifth (Example 4d). Weak, because Kennan's label for the fault is "Weak" and his rule begins "As a rule". Seven Bach marks to read and pin, one of them in No. 1, bar 2, which changes the pinned "faults nothing but the dissonances" reading and is named there.
8. **`Style::Guidelines::AvoidDoubledLeadingTone`** (harmony leaf; p. 23). Marks both voices on the leading tone of the piece's key on a strong beat, unless both step through it in contrary motion. Strong. Two Bach marks to read and pin. Measure the weak-beat doubling reached by leap and bring the count to Rob before adding it.
9. **`Style::Guidelines::KeepOneVoiceMoving`** (harmony leaf; pp. 17, 28, 76). Marks a span longer than one beat in which neither voice attacks, the beat read from `Meter#beats_per_bar` so that 3/8, 9/8, and 4/4 agree; nothing is marked from the final arrival on. Weak, because "an occasional brief slackening of the motion is quite acceptable". One Bach mark to read and pin.
10. **Close.** The spec for the summary's line (below), both leaf class comments, the CHANGELOG entry under Unreleased written from the diff, then `bundle exec rake validate` and `bundle exec rake spec`, judged by exit status.

Each of steps 3 to 9 is one commit holding:

- the class in `lib/head_music/style/guidelines/`, its `require` in `lib/head_music.rb`, and Kennan's sentence and page in the class comment;
- name, instruction, and violation in `lib/head_music/locales/en.yml` only, then `rake style:snapshot_english` for `spec/fixtures/style/english_strings.yml`;
- the item in `lib/head_music/style/guides/eighteenth_century_melody.rb` or `eighteenth_century_harmony.rb`, and the lists in `spec/head_music/style/guides/base_spec.rb`, `eighteenth_century_melody_spec.rb`, and `eighteenth_century_harmony_spec.rb`;
- the Bach reading in `guide_eighteenth_century_inventions_spec.rb`: the marked positions in all fifteen inventions, each departure with its bar and a sentence, and any existing pin that moves named beside it;
- `rake style:snapshot_corpus_fitness`, with the moved rows read and counted for the CHANGELOG;
- `bundle exec rubocop -a`.

Apply the adoption rule at each step: more than twelve remaining marks, or departures that turn out to be one idiom, stop the step and go to Rob.

### Data model changes

None. No public class changes shape; `EighteenthCenturyHarmony.items_by_tier` gains four secondary items and `EighteenthCenturyMelody` three.

### Tests

- One guideline spec per class in `spec/head_music/style/guidelines/`, in ABC with the `assess` helper: an example for each clause, positive and negative, each negative breaking exactly one clause. Each pins a rest between the notes, a tied note, and for the metric items a case in 3/8 and one in 9/8. Delete each clause in turn and confirm an example fails.
- The Bach reading for each item across the fifteen fixtures.
- `eighteenth_century_melody_spec.rb`: one line holding an augmented second, a pair of leaps that outlines no chord, and two large leaps one way is faulted for each of the three and for nothing else new.
- The three closes still grade 1.0 in both voices; if an item marks one, that is a finding to read before the pin is touched.
- `guide_strings_spec.rb`: the count of taught strings stays 76, since every new item is secondary.

### Risks and open questions

- **The three hand transcriptions** are 550 to 690 notes each from a score image. The two encodings catch wrong notes, but a difference between the Bach-Gesellschaft text and both encodings has to be settled by eye.
- **`'old-relative` in Nos. 3, 4, and 8** may read octaves differently under LilyPond 2.26. The Humdrum check catches it; the fix is by hand.
- **The chord vocabulary** is wider than Kennan's examples prove. They exclude the major seventh and stacked fourths; they do not show a minor or half-diminished seventh either way. Without those two the item marks Bach seven times, with them three.
- **The seven direct-fifth marks and the three chord-outline marks are unread.** Any of them may be a gap in the definition.
- **Suite time.** Fifteen whole inventions under seven items; grading one whole invention with the full guide took 1.1 s of CPU.
- **Each new secondary item thins the others.** The eighteenth-century rows of the pinned corpus (588 mentions in `corpus_fitness.json`) move with every step.

## Implementation Notes

All seven items are in. Each was measured again on the committed fixtures, and every mark on Bach is pinned by bar in `spec/head_music/style/guide_eighteenth_century_inventions_spec.rb`.

| Item | Marks on Bach | Where |
| --- | --- | --- |
| `AvoidAugmentedSeconds` | 0 | |
| `AvoidConsecutiveLargeLeaps` | 0 | |
| `OutlineChordsWithLeaps` | 3 | Nos. 2 (bar 20), 8 (bar 15), 11 (bar 13) |
| `AvoidDirectPerfectConsonances` | 7 | Nos. 1 (into bar 2), 3 (into bars 5 and 42), 4 (into bar 36), 10 (bars 13 and 26), 11 (bar 9) |
| `AvoidParallelPerfectWithinBar` | 3 | Nos. 6 (bar 30), 13 (bar 13), 14 (bar 2) |
| `AvoidDoubledLeadingTone` | 0 | |
| `KeepOneVoiceMoving` | 2 | No. 2 (bars 2 and 12) |

Left as built, and open to change:

- The three direct fifths in Nos. 1 and 3 are the move Kennan allows into an octave (upper voice steps, bass leaps a fifth), arriving on a fifth. The rule follows Kennan's wording and marks them (confirmed with Rob on 2026-12-03).
- The doubled leading tone is read from the local key: the region `KeyFinder` finds in the bar where the note begins, called with `change_penalty: 0.5`, `window: 0`, and the new `home:` option set to the notated key (a mode counts as the major or minor key on its tonic, by its third). Read from the piece's key the item marked No. 6, bar 32, and No. 12, bar 9, both in passages that had modulated; it now marks nothing in the fifteen. Penalties from 0.4 to 0.8 agree; at 0.3 the item's own two-bar examples change key within themselves, at 1.0 the mark in No. 12 returns, and without `home:` thirteen of those examples fail. Bach offers no positive case, so the spec's G major passage inside C major is the only proof that a local leading tone is caught. Doublings on weak beats are not marked; the inventions hold eleven that are not stepped through in contrary motion (nineteen when read from the piece's key).
- The parallels item marks a diminished fifth that moves straight to a perfect fifth (p. 20, Example 3c; none in the inventions), and not with a note between, where the dissonance may have resolved. It does not build Kennan's Example 19 exception on p. 47 (consecutive fifths whose second is unessential "may be used freely"): telling an unessential note needs the implied chord, which the gem does not read for two free voices. Both decided with Rob on 2026-12-03.
- Nothing is measured within a bar's length of the final arrival (the approach exempted with Rob on 2026-12-03; the bar's length is Claude's reading of it, since a short note follows the halt in No. 3): the halt in No. 3, bar 58, is in a bar Kennan prints among his final cadences (p. 28, Example 16c). This rests on his example, not on a sentence of his, and lets a student's halt before the last note pass.
- The halt is measured against the passage's own motion, not the beat, after a rereading of p. 76 (decided with Rob on 2026-12-03): the unit is the commonest distance between attacks in either voice, one unit missed is Kennan's "brief slackening", and more than two units without an attack is a halt. The plan's beat version marked a half note in quarter motion and every species example in the corpus. The two marks in No. 2 are dotted eighths that carry an ornament the fixture leaves out.

The fixtures: Nos. 2, 3, 4, 5, 7, 8, 10, 11, 13, 14, and 15 from Mutopia, with three notes corrected against the Bach-Gesellschaft print (No. 5 bar 17, No. 7 bar 16, No. 13 bar 15); Nos. 6, 9, and 12 by hand from the Bach-Gesellschaft print. No. 9 differs from the Humdrum encoding by one note, in bar 21, where it follows the print.
