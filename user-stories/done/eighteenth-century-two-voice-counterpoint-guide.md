<!--
metadata:
  created_at:   2026-11-15T19:12:18-05:00
  activated_at: 2026-11-28T21:27:57-08:00
  planned_at:   2026-11-28T21:55:22-08:00
  finished_at:  2026-11-28T23:11:12-08:00
  updated_at:   2026-11-28T23:11:12-08:00
-->

# Story: Eighteenth-Century Two-Voice Counterpoint Guide

## Summary

AS a consumer of the gem grading Bach-style two-voice writing (BardTheory's invention units, 11 and 13)
I WANT a guide for eighteenth-century free counterpoint
SO THAT tonal two-voice writing is judged by its own rules (implied harmony, accented dissonance, the authentic cadence) instead of species rules it routinely breaks

## Acceptance Criteria

### The guide

- A registered composite guide, `eighteenth_century_counterpoint`, of two new registered leaves, `eighteenth_century_melody` and `eighteenth_century_harmony`. It grades either voice of a two-voice flow, and neither voice has to be a cantus firmus
- `Guide.get("eighteenth_century_counterpoint").with(bars: 8..12)` passes a length to the harmony leaf, as the free species guide does
- Every guideline in the two leaves has a cited source for this style, and none is there only because a species guide has it. The species cores (`MELODIC_CORE`, `HARMONIC_CORE`) are not inherited: measured on Bach, most of their items mark what this style does on purpose (see Decisions 9 and 10)
- Nothing disqualifies: every fault lowers the grade

### Rhythm

- A melody guideline, `AllowEighteenthCenturyRhythmicValues`, primary in the melody leaf:
  - note values from the whole note to the thirty-second, each with at most one dot, tied freely
  - judged against the meter: a dotted or tied note that is followed directly by a shorter note begins on a position at least as strong as that shorter note's, read from `Position#strength`, so the rule holds in 3/8, 3/4, 4/4, and 9/8 alike

### Dissonance

- A harmony guideline, `EighteenthCenturyDissonanceTreatment`, primary in the harmony leaf. A dissonance between the voices is no fault in itself, on a strong beat or a weak one. It is a fault when neither voice explains it. Either voice explains it by:
  - resolving by step to a consonance, directly or through one more dissonance that steps on the same way. However the note was reached, this is the passing tone and the neighbor tone (accented or not), the appoggiatura (reached by leap), and the suspension and the retardation (held or struck again, resolving down or up)
  - an escape tone that is not on a strong beat
  - an anticipation, on a weaker position than the note it anticipates
  - changing tones (the double neighbor)
  - a suspension or retardation whose resolution is delayed by other notes, arriving by the second strong beat after it
- A dissonance is also no fault when it is an essential interval, both notes belonging to the implied harmony: a tritone anywhere, and a fourth, a minor seventh, or a major second between notes that are each reached and left by leap
- A rest breaks a figure: a dissonance followed by a rest is unresolved, and a note entering after a rest has no approach
- When no voice explains a dissonance, every voice that attacked into it is marked

### Cadence

- A harmony guideline, `AuthenticCadence`, primary in the harmony leaf: the lower voice moves from the fifth degree to the tonic while the upper voice, sounding over that fifth degree, steps to the tonic from the second degree or from the leading tone a half step below. An anticipation of the tonic may stand between the upper voice's approach and its arrival. After the arrival either voice may add only notes of the tonic triad, and both end on the tonic
- The story first asked for this as `ClausulaVera.with(forms: [:authentic])`. That form was never built (the call raises `ArgumentError` today), and it is built here as a guideline of its own (see Decision 6)

### Implied harmony

- What the gem checks of the implied harmony is what it can read without naming chords: essential intervals are told from unessential ones in the dissonance guideline, the cadence implies the dominant in root position moving to the tonic, and two background items hold the strong beats to Kennan's choice of intervals (`PreferImperfect`, `NoParallelPerfectOnDownbeats`)
- Roman-numeral analysis, the quality of a progression, harmonic rhythm, and the uses of the six-four chord are not graded. Planning measured why (see Decision 5)

### Strings

- In every locale (en, de, es, fr, it, ru; en_GB where its wording differs from en): the three guide instructions and the name, instruction, and violations of the three new guidelines, held by the `TAUGHT_LEAF_GUIDES` guard in `spec/head_music/style/guide_strings_spec.rb`. Guide display names stay derived from the key, as they are for every guide

### Bach

- Specs grade seven passages from Bach's two-part inventions, read through the gem's own readers: No. 1 whole (the MusicXML fixture), the three kern openings already in the repository (Nos. 4, 8, 10), and three new kern fixtures holding the closing bars of Nos. 4, 8, and 10
- "Cleanly" means:
  - `AllowEighteenthCenturyRhythmicValues` leaves no mark on any of the fourteen voices
  - `EighteenthCenturyDissonanceTreatment` leaves no mark except at moments the spec names one by one, each with the bar, what Bach wrote, and why the gem cannot read it. The spec asserts the marks are exactly those, so a new mark fails and so does one that disappears
  - `AuthenticCadence` leaves no mark on the four passages that end a piece, and marks the three openings, which stop in mid-phrase
  - on the three closing passages every item of both leaves is adherent in both voices, so the composite grade is 1.0
- CHANGELOG entry under Unreleased

## Notes

Split from the free species story during its pre-planning (2026-11-15), when that story settled on species technique. It builds on that story's shared changes: metric strength from the meter and "either voice can explain a dissonance."

### Depends on

- [free-species-guide](../done/free-species-guide.md), [escape-tone-recognition](../done/escape-tone-recognition.md), [cambiata-and-double-neighbor-fifth-note](../done/cambiata-and-double-neighbor-fifth-note.md), all finished
- [free-species-with-imitation-guide](../done/free-species-with-imitation-guide.md) and [free-species-with-sequence-guide](../done/free-species-with-sequence-guide.md), finished: their guidelines are what Decision 7 would add to this base

### Decisions from planning (2026-11-28)

Measured with throwaway scripts in `user-stories/tmp/eighteenth-century-prototype/` (untracked scratch; the plan does not depend on them). `guide.rb` there holds the three guidelines as scratch classes on the gem's own `Guideline` API and grades the fixtures with them. Counts "in the fifteen inventions" were read from the Humdrum encodings in a scratch directory, never committed.

1. **Name.** `eighteenth_century_counterpoint`, with leaves `eighteenth_century_melody` and `eighteenth_century_harmony`. No registered guide names its voice count, though every one of them grades two voices, and the key is what consumers store.
2. **One rule for the stepwise figures, from the resolution and not from the approach.** Kennan: "The chief point to remember in using these nonharmonic tones is that they must be resolved stepwise—with the exception of the escape tone, of course" (p. 42). So the passing tone, the neighbor tone, the appoggiatura, the suspension, and the retardation are one clause: the dissonant note steps to a consonance. The approach tells them apart by name and changes nothing in the grade. This is also how the species assumption is reversed: `DissonanceFigures` never read the beat. The assumption that a strong beat is consonant lives in two places, the downbeat clause of `FreeDissonanceTreatment#faults_at` and the `ConsonantDownbeats` item, and this guide has neither.
3. **What needs new detection.** In `DissonanceFigures`: `resolved_by_step?` (new) and `anticipation?` (new). `escape_tone?` and `double_neighbor_member?` exist and are used as they are. The suspension and the retardation are told by the guideline, which knows what is held against what. Accented passing and neighbor tones need nothing new.
4. **A rest breaks a figure, and the escape tone is not on a strong beat.** The guideline builds one `DissonanceFigures` for each phrase of a line (the notes between rests), so every predicate stops at a rest and the species guidelines, which build theirs from the whole line, are unchanged. The escape tone is refused where `Position#strong?` is true. Measured in the fifteen inventions, the metric condition changes two moments of 1364, so the choice is a matter of the sources and not of the corpus. The anticipation is weaker than the note it anticipates, which is what the word means; in the inventions that condition changes nothing.
5. **Implied harmony: chord names are out, on a measurement.** Over the four fixtures (190 beats), `Analysis::Sonority` names a triad or a seventh chord from the pitches of both voices in 19 beats (10%), and in 43 (23%) once nonharmonic tones are dropped; by the bar, in 4 and 12 of 56. A rule about progressions needs two named chords in a row, which happens 23 times in 189. Two voices do not spell enough of a chord often enough to grade a progression. What they do spell, and what the plan grades, is the difference between an essential and an unessential interval: of the 1364 dissonant moments in the fifteen inventions the rule in the acceptance criteria explains all but 69 (5%). Without the essential fourths and sevenths it leaves 99; with the tritone counted as a dissonance to be explained, 136 of 1660.
6. **The cadence is its own guideline.** `ClausulaVera::FORMS` holds one form and `.with(forms: [:authentic])` raises. Building the second form inside that class would put the authentic cadence under the name "Clausula vera", with a second set of name, instruction, and violation strings chosen by configuration in three overrides, and the two forms share no logic: the clausula vera reads the last two notes of each voice and the interval between them; the authentic cadence reads a bass motion, an anticipation, and what follows the arrival. Kennan calls it the authentic cadence (p. 27). `ClausulaVera` is left as it is.
7. **Imitation and sequence on this base: configuration, in a story of its own.** The harmony leaf should take `imitation:` and `sequence:`, each a Hash of that guideline's settings, and add `ImitativeOpening` and `SequentialPassage` as primaries. Separate leaves, as the free species guides have, cannot ask for both, and an invention exercise wants both. Flat keywords cannot either: `offset:`, `kind:`, and `transposition:` belong to both guidelines. `AvoidOverlongSequences` needs a `limit:` first: `Guide.get!("free_species_with_sequence").with(statements: 4)` gives a four-statement sequence full credit for the sequence and then marks its fourth statement. None of this is in the acceptance criteria, so it is proposed as a follow-up (see Scope).
8. **Raw count, as the other dissonance guidelines score.** One mark for each note that attacks into an unexplained dissonance, each at the penalty factor. On a whole invention that is severe (No. 1: three marks in the upper voice, 0.236 for the item), which is why "cleanly" names its exceptions instead of setting a floor.
9. **The melody leaf holds only what has a source and passes Bach.** `MELODIC_CORE` and the moving craft were measured on the fixtures under `free_species_melody`: `SingableRange` (voices span an eleventh to a twenty-second), `SingableIntervals`, `MostlyConjunct` (No. 10 is broken chords), `NoRestsAfterNote`, `LimitOctaveLeaps`, `ConsonantClimax`, `AlwaysMove`, and `Diatonic` all mark Bach. `EndOnTonic` is kept.
10. **The harmony leaf's background is two items.** Measured on the four inventions whole: `ConsonantDownbeats` contradicts the accented dissonance; `ApproachPerfectionContrarily` marks the cadence this guide requires (the leading tone rising to the tonic over a bass leaping from the fifth degree is similar motion into an octave; Kennan calls it "good", p. 20); `NoParallelPerfectAcrossBarline` marks No. 10's final cadence; `NoParallelPerfectWithSyncopation` counts fifths by contrary motion inside a broken chord; `AvoidCrossingVoices` marks five of the fifteen inventions and its only source is an exercise direction ("For the time being, the voices should not cross", p. 37); `PreferContraryMotion` and `IndependentTextures` mark No. 10, where both voices run in eighths through a sequence. `NoParallelPerfectOnDownbeats` and `PreferImperfect` have sources and leave the four inventions unmarked.

### Sources

**Kent Kennan, *Counterpoint: Based on Eighteenth-Century Practice*, 3rd ed.**, full text at archive.org, item `KentKennanCounterpoint` (`https://archive.org/download/KentKennanCounterpoint/Kent%20Kennan%20-%20Counterpoint_djvu.txt`). Page numbers are read from the running heads of that text, not from a page image. Quotations are exact.

- p. 18, the principles: "4. The lines must imply a good harmonic succession." "5. In this style, the voices must be primarily consonant with each other, dissonance being present, but in smaller quantities than consonance."
- p. 13: "When two or more leaps are made in the same direction, the ear interprets all the notes as belonging to the same harmony, assuming that none of them is dearly nonharmonic." (The misspelling is the scan's.)
- pp. 16-17: "Where there is a choice between motion on a strong beat and motion on a weak beat, the latter arrangement is generally preferable, so that there will be a sense of propulsion into the strong beat, and so that the length of the note and the strength of the beat will be mutually supportive."
- p. 19: parallel octaves and unisons; p. 20: "Any two parallel perfect 5ths are poor". p. 47, of two notes against one: "with parallelism on strong beats ... bad".
- p. 21: "the use in both voices of the same values (sixteenth notes, eighth notes, and an occasional quarter note) gives the two a high degree of rhythmic unity."
- p. 22: "the open 5th is used sparingly in this style, since it tends to impart a certain archaic quality."
- p. 27: "To be convincing in this style, authentic cadences must imply one of the following harmonic successions" (each ends V I), and "Observe that in authentic cadences the dominant chord is always employed in root position."
- p. 30: "An essential interval is one in which both notes belong to the harmony implied. In an unessential interval at least one of the notes is foreign to the harmony (nonharmonic). It then resolves to a harmony note or becomes harmonic itself as the other voice moves." The chart on the same page gives the augmented fourth and diminished fifth as "fairly frequent; usable principally as essential intervals implying V7", the major second and minor seventh as "infrequent as essential intervals", and the minor second, major seventh, and perfect fourth as "very infrequent as essential intervals".
- p. 32: "While the 4th can seldom be employed essentially in note-for-note counterpoint, in other species of counterpoint it occasionally occurs essentially on a weak beat in a fast tempo or with a short time value (Example 22)." Example 22 is from Inventions 14 and 4.
- p. 39: "A passing tone is a nonharmonic tone that moves by whole or half step from one harmonic tone to another (occasionally to another passing tone which then re-" (the scan loses the rest of the sentence at the page turn).
- p. 40: "A neighbor tone (or auxiliary) is a nonharmonic tone a whole step or a half step above or below a harmonic tone. It is approached from the harmonic tone and returns to it." "Changing tones ... are two neighbor tones used in succession. They may or may not be approached from the harmonic tone of which they are neighbors, but they always proceed to it." "An appoggiatura (“leaning tone”) is a nonharmonic tone approached by leap and resolved stepwise, most often in the direction opposite to the leap. In its characteristic form, it is accented; that is, it occurs either on a strong beat with the resolution following on the next beat, or on the first part of a beat with the resolution taking place on the second half of that beat." "An escape tone, or echappee, is a nonharmonic tone which, in its most usual form, is approached from a harmonic tone one scale step below, and which then leaps downward to a harmonic cone" (the scan's "cone" is "tone").
- p. 42: the sentence in Decision 2, and "A suspension is a member of one harmony tied over or repeated as a nonharmonic tone in the next, and normally resolved downward into that harmony. Suspensions that resolve upward are sometimes called “retardations.”" "An anticipation is a nonharmonic tone that occurs just in advance of the harmony to which it belongs. Its most frequent position is in cadences."
- p. 44: "Very rarely, the major 2nd and the minor 7th may occur as essential intervals in 2:1, providing that the other members of the implied seventh chord precede or follow closely".
- p. 45: "Sometimes a 4th in the 1:1 version can be filled in with two adjacent passing tones, one of them accented".
- p. 68: "Suspensions do not always resolve directly; the resolution may be delayed by the insertion of one or more notes between the suspended note and the note of resolution (Example 19)." Example 19 is from Invention 3.

**Gauldin and Benjamin** are named in `~/Documents/_music-study/counterpoint/counterpoint-sources.txt` and neither is on disk (Spotlight finds no file for either). Every rule here rests on Kennan alone.

**Bach, two-part inventions**, Bach-Gesellschaft text. No. 1 is in the repository whole. Nos. 4, 8, and 10 are the Mutopia Project's LilyPond sources (Allen Garvin, `copyright = "Public Domain"`): `https://raw.githubusercontent.com/MutopiaProject/MutopiaProject/master/ftp/BachJS/BWV775/bach-invention-04/bach-invention-04.ly`, `.../BWV779/bach-invention-08/bach-invention-08.ly`, `.../BWV781/bach-invention-10/bach-invention-10.ly`. The Humdrum encodings (`https://raw.githubusercontent.com/humdrum-tools/inventions/master/kern/inven04.krn` and so on) are Huron's, with derivative formats reserved: for checking in a scratch directory only, never committed.

### Scope

- Two voices.
- Not graded, each with what planning measured:
  - **Chord names, progressions, harmonic rhythm, the six-four chord** (Kennan pp. 24-27): Decision 5.
  - **Essential sevenths in a line that moves by step, the cadential fourth, and passing tones in a compound line.** These are the named Bach exceptions in step 6.
  - **Pedal points** (p. 42). Five moments in the fifteen inventions rest on one, none in the fixtures.
  - **An escape tone left by more than a third.** `escape_tone?` asks for a third; Kennan names no size. Thirteen moments in the fifteen inventions, none in the fixtures.
  - **Changing tones not approached from their main note** (p. 40). `double_neighbor_member?` asks for the main note on both sides. Six moments, none in the fixtures.
  - **The preparation at least as long as the suspension** (p. 69).
- Proposed follow-up stories (not created):
  - **Imitation and sequence on this base**: Decision 7, with a whole-invention check of `SequenceFinder`.
  - **Eighteenth-century background craft**: direct fifths and octaves with Kennan's cadence exception (p. 20), parallels within the bar (pp. 47, 64), a halt in both voices at once (pp. 16-17, 28; the two voices of fourteen of the fifteen inventions never go more than a beat without an attack), the doubled leading tone (p. 23), two large leaps in one direction (p. 14; none in the fifteen inventions), the melodic augmented second (p. 12).
  - **Reading implied harmony**: chord tones by the beat, which the three kinds of named exception all wait on.

### Downstream

BardTheory's invention units store the key `eighteenth_century_counterpoint` and any options beside it, and call `.with` again when they grade, since a configured composite has no key of its own.

## Implementation Plan

### Approach

Three new guidelines, two new predicates on `DissonanceFigures`, two leaf guides that subclass `Guides::Base` directly, and a registered composite, in the shape `free_species` set. Build in this order, committing after each step: the predicates (1), the dissonance guideline (2), the cadence (3), the rhythm guideline (4), the guides and registry (5), the fixtures and the Bach spec (6), the strings in English and British English with the registry-wide specs (7), the translations and their guard (8), the snapshots (9), CHANGELOG (10).

**Every expectation marked (prototype) below came from scratch classes that follow this plan's algorithms. A passing spec built on them proves little.** For each Bach expectation, read the bars in the score before writing the spec: `spec/fixtures/notation/lily_pond/bach_invention_01.ly` for No. 1, a fresh download of the Mutopia text for the others. The dissonance exceptions in step 6 were read in the No. 1 LilyPond source while planning; the positions and counts were not checked beyond the prototype.

### Step 1. `DissonanceFigures`: two predicates

`lib/head_music/style/guideline/dissonance_figures.rb`. Both read only the notes and the dissonance test the object was built with, as `escape_tone?` does. Neither reads the meter.

- `resolved_by_step?(note)`: the note after `note` is a step from it and is consonant; or that note is itself dissonant, and the note after it is a step further in the same direction and consonant. False at the end of the line. A chain of two is the limit: Kennan's "two adjacent passing tones" (p. 45).
- `anticipation?(note)`: the note after `note` has the same pitch and is consonant.

Update the class comment's list of figures.

Each clause and the example that decides it, for `spec/head_music/style/guideline/dissonance_figures_spec.rb` (build the object as that spec already does, with a dissonance test from a second voice):

In 4/4 with `L:1/4`, upper voice over lower. Each was run through the scratch classes (prototype):

| Clause | Upper | Lower | Note | Result |
| --- | --- | --- | --- | --- |
| step to a consonance | `c d e2` | `C4` | D5 | true |
| the step must arrive on a consonance | `c d e2` | `C2 F2` | D5 (E5 over F3 is a seventh) | false |
| a second dissonance may carry it on | `d c B2` | `C D G,2` | D5 (a ninth, then a seventh, then a tenth) | true |
| the second step keeps the direction | `d c d2` | `C D B,2` | the first D5 | false |
| no third dissonance | `e d c B` | `D E D G,` | E5 | false |
| a leap away | `c d f2` | `C4` | D5 | false |
| `anticipation?` | `d c c2` | `B, D E2` | the first C5 | true |
| the next note has the same pitch | `d c B2` | `B, D G,2` | C5 | false |
| and is consonant | `d c c2` | `B, D D2` | the first C5 | false |

In Bach the chain of two decides Invention 4 bar 50, the second sixteenth, and Invention 10 bar 31, the fourth eighth (prototype).

### Step 2. `EighteenthCenturyDissonanceTreatment`

New file `lib/head_music/style/guidelines/eighteenth_century_dissonance_treatment.rb`, class `HeadMusic::Style::Guidelines::EighteenthCenturyDissonanceTreatment < HeadMusic::Style::Guideline`. Model the skeleton on `free_dissonance_treatment.rb` (`companion`, `sounding_notes`, `consonant_note?`, `dissonant_between?`), without `FigurePlacement`.

```ruby
def marks
  return [] unless companion&.notes&.any?

  HeadMusic::Style::Mark.for_each(faulty_notes.select { |note| note.voice == voice }.uniq.sort_by(&:position))
end
```

- **Moments.** `positions` (every attack of any voice, from `HarmonicContext`) where `dissonant_between?(voice, position)`.
- **Dissonant.** `HarmonicInterval.new(other, line, position)` has two notes, is `dissonance?(:two_part_harmony)`, and is not a tritone: `(simple_number == 4 && augmented?) || (simple_number == 5 && diminished?)`. A tritone therefore never needs explaining and counts as a consonance wherever another note resolves to it. Example it decides: Invention 4, bar 4, the downbeat, G4 over C♯3, both reached and left by leap (prototype).
- **Faults at a moment.** With `sounding` the note of each voice at the position: none if `essential_interval?(sounding)`, none if any sounding note is `treated?`, otherwise the notes of `sounding` attacked at the position.
- **`treated?(note, position)`**, where `figures` is the `DissonanceFigures` of the note's phrase and `attacked` is `note.position == position`:
  - `figures.resolved_by_step?(note)`, attacked or held. Decides: an accented passing tone on a downbeat (unmarked here, marked by `FreeDissonanceTreatment`); an appoggiatura reached by leap; a suspension held from the beat before.
  - `attacked && !note.position.strong? && figures.escape_tone?(note)`. Decides, in 4/4 with `L:1/4`: upper `c d B2` over lower `E2 G2`, the D on beat 2, is unmarked; upper `z c d B` over lower `z E2 G`, the D on beat 3, is marked in the upper voice (prototype). No moment of the seven Bach passages rests on this clause alone.
  - `attacked && figures.anticipation?(note) && note.position.strength < following.position.strength`. Decides: Invention 1, bar 6, the last sixteenth, G4 before the G4 of bar 7 (prototype); and a repeated note whose first attack is the stronger (marked).
  - `attacked && figures.double_neighbor_member?(note)`. Decides: Invention 1, bar 16, 16:2:480 (prototype).
  - `suspended?(note, position) && delayed_resolution?(note, position)`.
- **`suspended?`**: the note was attacked before the position, or the note before it in its phrase has its pitch.
- **`delayed_resolution?`**: among the later notes of the note's line attacked no later than `next_strong_beat(next_strong_beat(position))` (from `VoiceContext`), one is a step above or below the note and consonant. Model it on `FreeDissonanceTreatment#resolution`, which takes only the step below. Decides: Invention 1, bar 16, the downbeat, G5 held over D4 and resolving to F5 two sixteenths later (prototype). If flay reports the two `resolution` methods, move the search to a small class under `lib/head_music/style/guideline/` that both call.
- **`essential_interval?(sounding)`**: both notes are `leapt_to_and_from?`, and the interval between them has `simple_number` 4 and is perfect, 7 and minor, or 2 and major. `leapt_to_and_from?(note)`: neither the note before it nor the note after it in its phrase is a step from it (a missing neighbor or a repeated pitch is not a step). Decides: Invention 10, bar 2, the third eighth, D5 over A3 in two broken chords (a fourth); Invention 1, bar 21, 21:4:480, F4 over G2 (a seventh) (prototype). Constructed: upper `a f d2` over lower `E G, B,2` is unmarked (a minor seventh at beat 2), and upper `g b e2` over lower `E C G,2` is marked in both voices (a major seventh) (prototype).
- **Phrases.** `line.notes.slice_when { |earlier, later| earlier.next_position < later.position }`, memoized for each voice. One `DissonanceFigures` for each phrase, memoized by identity (`{}.compare_by_identity`), built with `notes: phrase`, `melodic_intervals: phrase.each_cons(2).map { |pair| HeadMusic::Analysis::MelodicInterval.new(*pair) }`, and `dissonant: ->(candidate) { !consonant_note?(candidate) }`. Decides: `c d z e` over a bass that makes the D dissonant is marked, where `c d e` is not.
- The class comment gives the rule in six lines and Kennan's pages (30, 40, 42, 68).

`lib/head_music.rb`: require it in the alphabetical guideline list (after `head_music/style/guidelines/dissonance_figure_detection`; check the neighbors).

Cost was not measured while planning. Measure CPU time for one voice of Invention 1 whole and say what it is; `phrase.include?(note)` and `line.index(note)` inside the per-moment loop are the places to look if it is slow.

### Step 3. `AuthenticCadence`

New file `lib/head_music/style/guidelines/authentic_cadence.rb`, class `HeadMusic::Style::Guidelines::AuthenticCadence < HeadMusic::Style::Guideline`.

```ruby
UNRAISED_VIOLATION_KEY = "guidelines.authentic_cadence.violations.unraised"

def marks
  return [] unless notes.any? && companion&.notes&.any?
  return [] if cadence?

  HeadMusic::Style::Mark.for_all(notes.last(2))
end
```

`bass` is `voice` when `bass_voice?` (from `VoiceContext`) and the companion otherwise; `treble` is the other.

`cadence?`: both voices' last notes are spelled as the tonic, and some pair of consecutive bass notes `(dominant, arrival)`, searched from the end, satisfies all of:

1. `dominant` is scale degree 5 (`HeadMusic::Rudiment::ScaleDegree.new(key_signature, note.pitch.spelling).degree`) and `arrival` is spelled as the tonic. Decides: a bass stepping 2 to 1 under 7 to 1 (the clausula vera) is marked.
2. The treble attacks a tonic note, `goal`, at `arrival.position`. Decides: Invention 10's last bar, where the bass's later D3 to G3 inside the tonic arpeggio is not the cadence, because the treble attacks nothing there.
3. `approach` is the treble note before `goal`, or the one before that when the note before `goal` has `goal`'s pitch (the anticipation). Decides: Invention 4's close, E4 D4 | D4.
4. `approach` sounds with some bass note on scale degree 5 (their spans overlap: each begins before the other ends). Any bass note on that degree counts, not only `dominant`. Decides: upper `e d2 c|c4` over lower `C G F G|C4`, where the second degree ends as the last G begins, is unmarked (prototype); in Bach it is the close of Invention 9, which is not a fixture.
5. `approach` to `goal` is a step that descends, or a minor second that ascends. Decides: the leading tone a whole step below the tonic in a minor key is marked, with the `unraised` sentence.
6. Every note of either voice attacked after `arrival.position` is on scale degree 1, 3, or 5. Decides: Invention 10's close, G4 D4 B3 G3 over G2 B2 D3 G3 after the arrival, is unmarked; a passage that goes on after a cadence is marked.

`violation_key`: `UNRAISED_VIOLATION_KEY` when the cadence is found with clause 5 loosened to any ascending step, and not found otherwise; else the default. `self.violation_keys(config = {})` returns both, as `ClausulaVera` does.

A missing cadence is one mark at the penalty factor, as a missing clausula vera is. The class comment quotes Kennan p. 27.

Constructed examples, in 4/4 with `L:1/4`, each run through the scratch class (prototype): upper `e d c B|c4` over lower `C F G G,|C4` is unmarked, and so is `e f e d|c4` over `C D G G,|C4`; `e d c B|c4` over `C F E D|C4` (the clausula vera) is marked in both voices; `e d c B|c G E C` over `C F G G,|C4` is unmarked and `e d c B|c d e c` over `C F G G,|C2 G,2` is marked; in A minor `c B A G|A4` over `A, D E E,|A,4` is marked and the same with `^G` is not.

Final cadences (prototype, Humdrum scratch): the rule is met by fourteen of the fifteen inventions. Invention 6 is not: its bass goes from the fifth degree through the third to the tonic. It is not a fixture.

`lib/head_music.rb`: require it in the alphabetical list (after `head_music/style/guidelines/approach_perfection_contrarily`).

### Step 4. `AllowEighteenthCenturyRhythmicValues`

New file `lib/head_music/style/guidelines/allow_eighteenth_century_rhythmic_values.rb`, class `HeadMusic::Style::Guidelines::AllowEighteenthCenturyRhythmicValues < HeadMusic::Style::Guideline`. It does not subclass the fifth species guideline: none of that class's rules holds here.

```ruby
PERMITTED_UNIT_NAMES = %w[whole half quarter eighth sixteenth thirty-second].freeze

def marks
  HeadMusic::Style::Mark.for_each(notes.reject { |note| permitted_values?(note) && placed?(note) })
end
```

- `permitted_values?(note)`: every value of `note.rhythmic_duration.values` has a `unit_name` in the list and at most one dot. Decides: a sixty-fourth note, a breve, and a double-dotted quarter are each marked; a thirty-second and a dotted eighth are not.
- `placed?(note)`: true unless the note is tied (`values.length > 1`) or dotted, the next note of the voice begins where it ends (`following_note(note).position == note.next_position`), and that note is shorter (`rhythmic_duration.total_value`). Then true when `note.position.strength >= following.position.strength`. Decides, in 4/4 with `L:1/8` (prototype): `c3 d e2 f2` is unmarked; `z c3 d2 z2` (a dotted quarter begun on the second eighth, with the note after it on beat 3) is marked at the dotted quarter; `z c- c2 d2 z2`, the same rhythm tied, is marked; `c2- c d e2 f2` is unmarked. Add one in 9/8: a dotted quarter on the fourth eighth followed by an eighth is unmarked.

Measured in the fifteen inventions (prototype, Humdrum scratch): the values are whole through thirty-second with no double dot, and of 90 dotted and 175 tied notes one breaks the placement rule (Invention 12, bar 20, a dotted half in the lower voice). None is in the fixtures. The class comment quotes Kennan pp. 16-17 and p. 21.

`lib/head_music.rb`: require it beside the other `allow_*` guidelines.

### Step 5. The guides and the registry

Both leaves subclass `HeadMusic::Style::Guides::Base` directly and declare their own category, so nothing is inherited from the species markers.

`lib/head_music/style/guides/eighteenth_century_melody.rb`:

```ruby
class HeadMusic::Style::Guides::EighteenthCenturyMelody < HeadMusic::Style::Guides::Base
  def self.category = :melody

  gate_items HeadMusic::Style::Guidelines::MinimumNotes.with(3)
  primary_items HeadMusic::Style::Guidelines::AllowEighteenthCenturyRhythmicValues
  secondary_items HeadMusic::Style::Guidelines::EndOnTonic
end
```

`lib/head_music/style/guides/eighteenth_century_harmony.rb`:

```ruby
class HeadMusic::Style::Guides::EighteenthCenturyHarmony < HeadMusic::Style::Guides::Base
  def self.category = :harmony

  def self.items_by_tier(bars: nil)
    normalize(
      gate: [HeadMusic::Style::Guidelines::SetAgainstAnotherVoice, HeadMusic::Style::Guidelines::MinimumNotes.with(3)],
      primary: [
        HeadMusic::Style::Guidelines::EighteenthCenturyDissonanceTreatment,
        HeadMusic::Style::Guidelines::AuthenticCadence
      ],
      secondary: [
        HeadMusic::Style::Guidelines::NoParallelPerfectOnDownbeats,
        HeadMusic::Style::Guidelines::PreferImperfect,
        (HeadMusic::Style::Guidelines::BarCount.with(bars) if bars)
      ]
    )
  end
end
```

Each class comment says what the guide teaches, that its items are Kennan's and not the species cores, and (harmony) that `bars:` is background as it is in `FreeSpeciesHarmony`. Check how `FreeSpeciesHarmony` passes an Integer to `BarCount` and do the same.

- `lib/head_music/style/guide.rb`: add both classes to `GUIDE_CLASSES` after `FreeSpeciesWithSequenceHarmony`, and `"eighteenth_century_counterpoint" => %w[eighteenth_century_melody eighteenth_century_harmony]` to `COMPOSITE_MEMBERS`.
- `lib/head_music.rb`: require both guide files before `head_music/style/guide`.

`spec/head_music/style/guides/base_spec.rb` holds every melody guide to `MELODIC_CORE` and every harmony guide to `HARMONIC_CORE`. Exempt these two by key in those two loops, with a comment giving the reason (Decisions 9 and 10), and in the same change:

- the counts: 17 melodic guides become 18, 10 harmonic become 11
- add `"eighteenth_century_harmony" => %w[AuthenticCadence EighteenthCenturyDissonanceTreatment MinimumNotes NoParallelPerfectOnDownbeats PreferImperfect SetAgainstAnotherVoice]` to "the harmony guides hold the rules they held"
- add one example that `eighteenth_century_melody` holds exactly `AllowEighteenthCenturyRhythmicValues`, `EndOnTonic`, and `MinimumNotes`, so the exemption cannot hide a dropped rule
- "the harmonic cores are background" passes unchanged: `NoParallelPerfectOnDownbeats` is secondary here

New specs `spec/head_music/style/guides/eighteenth_century_melody_spec.rb` and `eighteenth_century_harmony_spec.rb`, after `free_species_melody_spec.rb` and `free_species_harmony_spec.rb`: membership by tier; `BarCount` only with `bars:`; neither voice need be a cantus firmus; a passage with an unresolved dissonance grades lower than the same passage with it resolved, and the difference comes from the dissonance item alone; `ConsonantDownbeats` is not among the items.

Other registry-wide specs, each changed deliberately:

- `spec/head_music/style/guide_spec.rb`: `all.length` 37 to 40; add the three keys to `published_keys`
- `spec/head_music/style/guides/composite_guide_spec.rb`: add the composite to `expected_members`; examples that `.with(bars: 8..12)` reaches the harmony leaf, keeps the display name "Eighteenth Century Counterpoint" and the instruction, has a nil `key`, and that an unknown option raises
- `spec/head_music/style/guide_species_diagonal_spec.rb`: add the composite to those with no diagonal, and to the comment

### Step 6. Fixtures and the Bach spec

**New fixtures**, three closing passages. The ABC below was transcribed from the Mutopia text while planning (the lower voices by the relative-pitch converter the earlier stories used, the upper voices by hand from the same text) and equals the Humdrum encodings note for note in a scratch check: position, pitch, duration, both voices, all three. Check it against the Mutopia text bar by bar before using it. Do not copy from Humdrum, and do not commit a Humdrum file. The ornaments are left out, as in the openings. Bar 1 of each fixture is the first bar named in its title.

```text
X:1
T:Invention 4, BWV 775, bars 49-52
C:Johann Sebastian Bach
M:3/8
L:1/16
K:Dm
V:upper clef=treble
d c B A G F|B ^C D E F G|A d F2 E D|D6|]
V:lower clef=bass
B,,3 C, B,, A,,|G,, B, A, G, F, E,|F, G, A,2 A,,2|D,,6|]
```

```text
X:1
T:Invention 8, BWV 779, bars 32-34
C:Johann Sebastian Bach
M:3/4
L:1/16
K:F
V:upper clef=treble
A, B, A, G, F,2 F E F2 A,2|B,2 F2 A,2 F2 G,2 E2|[A,CF]4 z4 z4|]
V:lower clef=bass
C,2 F, E, D, E, D, C, B,, C, B,, A,,|G,, A,, G,, F,, C, B,, A,, B,, C,2 C,,2|F,,4 z4 z4|]
```

```text
X:1
T:Invention 10, BWV 781, bars 30-32
C:Johann Sebastian Bach
M:9/8
L:1/16
K:G
V:upper clef=treble
g2 f2 e2 d2 c2 B2 A2 B2 c2|B2 A2 G2 F2 G2 A2 D2 G2 F2|G2 D2 B,2 G,6 z6|]
V:lower clef=bass
E,,6- E,,4 E,2 F,2 E,2 D,2|G,4 B,,2 E,2 D,2 C,2 D,4 D,,2|G,,6- G,,2 B,,2 D,2 G,6|]
```

Write each with `File.write(path, HeadMusic::Notation::ABC.parse(abc).to_kern)`, ending in a newline, to `spec/fixtures/notation/kern/bach_invention_04_close.krn`, `bach_invention_08_close.krn`, and `bach_invention_10_close.krn`. Note counts, upper and lower: 18 and 15, 16 and 22, 22 and 16 (prototype). Invention 8's last chord is read by its top pitch, F4. Then run `spec/head_music/notation/kern`, the specs that sweep the kern directory (`spec/head_music/notation/midi`, the MusicXML and MEI round trips), and `MUSESCORE_FIXTURES=1 bundle exec rake oracles`.

The three openings are not changed, so no existing spec's note counts move.

**New spec `spec/head_music/style/guides/eighteenth_century_counterpoint_inventions_spec.rb`**, with a header comment giving each fixture's source as `sequence_finder_inventions_spec.rb` does. Pick the upper voice as the one that enters first in Nos. 1, 4, 8, and 10 whole, and in the closing fixtures as the higher by mean pitch.

1. `AllowEighteenthCenturyRhythmicValues` leaves no mark on either voice of any of the seven passages (prototype).
2. `EighteenthCenturyDissonanceTreatment` marks exactly these, and nothing else in the seven passages (prototype; read each in the score first):

   | Passage | Position | Voices marked | What Bach wrote | Why it is marked |
   | --- | --- | --- | --- | --- |
   | No. 1 | 8:4:000 | both | D5 over C4. The lower voice's C4 is a neighbor between two D4s; the upper voice goes on D5 B4 C5 A4 | a limit of the rule: C4 returns to D4 under C5, the seventh of the dominant of G. An essential seventh in a line that moves by step; the gem reads no chord |
   | No. 1 | 8:4:480 | both | C5 over D4, that seventh | the same |
   | No. 1 | 21:4:240 | upper | C5 over G3 in the last bar: D4 C5 F4 B4 before the final C5 | a limit of the rule: the fourth over the dominant resolves to B4 after the F4 below it, in a compound line |
   | No. 4 opening | 17:3:240 | upper | F4, the last note of the fixture, over C2 | the fixture: it stops one sixteenth before the F4 this note anticipates |

   Build the expectation as a table in the spec and assert the marked positions of each voice equal it, so a fifth mark fails and so does a mark that goes away.
3. `AuthenticCadence` is adherent in both voices of No. 1 and of the three closing passages, and is marked in both voices of the three openings (prototype).
4. On the three closing passages, `Guide.get!("eighteenth_century_counterpoint").assess(voice)` is `adherent?` with fitness 1.0 for both voices (prototype).
5. On No. 1, every item of both leaves but the dissonance item is adherent in both voices (prototype). Do not pin the composite fitness; the prototype's were 0.874 and 0.899.
6. One example states the contrast the story is for: `free_species_harmony`'s `FreeDissonanceTreatment` marks the upper voice of No. 1 more than forty times (42 on the planning commit, `b2610478`), and this guide's item three times.

Also `spec/head_music/style/guidelines/eighteenth_century_dissonance_treatment_spec.rb`, `authentic_cadence_spec.rb`, and `allow_eighteenth_century_rhythmic_values_spec.rb`, built with `HeadMusic::Notation::ABC.parse` and the `assess` helper the free species guideline specs use. Each has one example for each clause named in steps 2 to 4, positive and negative, and each negative example breaks exactly one clause. For the dissonance guideline name each figure in an example of its own, with its Kennan page in the description: passing tone on a weak beat and on a downbeat, neighbor tone both ways, appoggiatura, suspension tied and struck again, retardation, a suspension with its resolution delayed, escape tone, anticipation, changing tones, two passing tones in a row, a tritone attacked by leap in both voices, the fourth and the seventh between broken chords, and for the faults: a dissonance left by leap on a strong beat, a dissonance before a rest, three parallel sevenths, a major seventh between two leaping notes. Also: when neither voice explains it, both voices are marked; when one voice holds a note the other voice's passing tone is dissonant against, neither is.

For each clause, delete it and confirm an example fails. A mutation script that copies the file aside, edits it, runs the spec, and restores it is how the last two stories did this; never `git stash`.

### Step 7. Strings in English

Use the Edit tool on the YAML files. `lib/head_music/locales/en.yml`, under `head_music.style.guidelines`, beside their alphabetical neighbors:

```yaml
allow_eighteenth_century_rhythmic_values:
  name: "Eighteenth-century note values"
  instruction: "Write in whole, half, quarter, eighth, sixteenth, and thirty-second notes, dotted or tied as the line needs. Begin a dotted or tied note on a beat at least as strong as the shorter note after it."
  violations:
    default: "Use whole notes through thirty-second notes with no more than one dot, and begin a dotted or tied note on a beat at least as strong as the shorter note that follows it."
authentic_cadence:
  name: "Authentic cadence"
  instruction: "Close with an authentic cadence: the lower voice moves from the fifth degree to the tonic while the upper voice steps to the tonic from the second degree or the leading tone."
  violations:
    default: "Close with an authentic cadence: bring the lower voice from the fifth degree to the tonic under an upper voice that steps to the tonic from the second degree or the leading tone, and follow it with nothing but notes of the tonic chord."
    unraised: "Raise the leading tone so it rises a half step into the tonic."
eighteenth_century_dissonance_treatment:
  name: "Eighteenth-century dissonance treatment"
  instruction: "Explain every dissonance between the two voices. On any beat it may resolve by step, as a passing tone, neighbor tone, appoggiatura, suspension, or retardation. Off the strong beat it may be an escape tone or an anticipation. It may belong to changing tones, or to the chord: a tritone, or a fourth or seventh between notes that are each reached and left by leap."
  violations:
    default: "Resolve this dissonance by step, or make it an escape tone or an anticipation off the strong beat, one of a pair of changing tones, or an interval of the chord."
```

and under `head_music.style.guides`:

```yaml
eighteenth_century_counterpoint:
  instruction: "Compose two voices in the free counterpoint of the eighteenth century, as in Bach's two-part inventions: note values as short as the thirty-second, dissonance on strong beats as well as weak ones wherever it resolves, and an authentic cadence to close."
eighteenth_century_melody:
  instruction: "Write each line in note values from the whole note to the thirty-second, placing dotted and tied notes with the meter, and end on the tonic."
eighteenth_century_harmony:
  instruction: "Write two lines together, explaining every dissonance between them as a nonharmonic tone or a chord tone, and close with an authentic cadence."
```

`lib/head_music/locales/en_GB.yml` takes the sentences that name a note value or a neighbor tone: `allow_eighteenth_century_rhythmic_values.instruction` and `.violations.default` (semibreves, minims, crotchets, quavers, semiquavers, demisemiquavers; "semibreves to demisemiquavers"), `eighteenth_century_dissonance_treatment.instruction` ("neighbour tone"), and the instructions of `eighteenth_century_counterpoint` and `eighteenth_century_melody` ("demisemiquaver", "semibreve"). Follow the wording of the file's `allow_free_species_rhythmic_values` and `free_dissonance_treatment` entries.

- `spec/head_music/style/guide_strings_spec.rb`: `guides.size` 37 to 40 and `items.size` 81 to 84.
- `spec/head_music/style/guide_item_strings_spec.rb`: add the three guidelines to `GUIDE_ITEM_STRINGS` in alphabetical place, each with `{}` and its default violation, then regenerate `spec/fixtures/style/english_strings.yml` with `bundle exec rake style:snapshot_english` and read the diff: only additions.

### Step 8. Translations and their guard

`spec/head_music/style/guide_strings_spec.rb`: add `eighteenth_century_melody` and `eighteenth_century_harmony` to `TAUGHT_LEAF_GUIDES` and `eighteenth_century_counterpoint` to the composites in `TAUGHT_GUIDES`. The canary `taught_template_keys.size` goes from 56 to 69: three keys for each of the rhythm and dissonance guidelines, four for the cadence, three guide instructions. Run it before adding the translations and confirm it fails on exactly those thirteen keys in each of the five locales. Update the comment that counts German's style leaves (89 of 315 today).

Proposed translations, unreviewed, in the voice of each file's free species entries. French takes a literal no-break space (U+00A0) before a colon or semicolon. Check each note-value word against `references/note-values-by-language.md` and the file's own entries. The terms: appoggiatura `Vorschlag`, `appoggiature`, `appoggiatura`, `apoyatura`, `аподжиатура`; escape tone `abspringende Nebennote`, `échappée`, `nota di sfuggita`, `escapada`, `брошенный вспомогательный тон`; anticipation `Antizipation`, `anticipation`, `anticipazione`, `anticipación`, `предъём`; retardation, as a suspension resolving upward; changing tones, each file's word for the double neighbor; authentic cadence `authentische Kadenz`, `cadence parfaite`, `cadenza perfetta`, `cadencia auténtica`, `автентическая каденция`.

**de**

- `allow_eighteenth_century_rhythmic_values`: name `Notenwerte des 18. Jahrhunderts`; instruction `In Ganzen, Halben, Vierteln, Achteln, Sechzehnteln und Zweiunddreißigsteln schreiben, punktiert oder übergebunden, wie die Linie es braucht. Eine punktierte oder übergebundene Note auf einer Zählzeit beginnen, die mindestens so schwer ist wie die der kürzeren Note danach.`; default `Nur Ganze bis Zweiunddreißigstel mit höchstens einem Punkt verwenden und eine punktierte oder übergebundene Note auf einer Zählzeit beginnen, die mindestens so schwer ist wie die der kürzeren Note, die ihr folgt.`
- `authentic_cadence`: name `authentische Kadenz`; instruction `Mit einer authentischen Kadenz schließen: Die Unterstimme geht von der fünften Stufe zur Tonika, während die Oberstimme schrittweise von der zweiten Stufe oder vom Leitton zur Tonika geht.`; default `Mit einer authentischen Kadenz schließen: die Unterstimme von der fünften Stufe zur Tonika führen, unter einer Oberstimme, die schrittweise von der zweiten Stufe oder vom Leitton zur Tonika geht, und danach nur noch Töne des Tonikadreiklangs setzen.`; unraised `Den Leitton erhöhen, sodass er mit einem Halbtonschritt in die Tonika steigt.`
- `eighteenth_century_dissonance_treatment`: name `Dissonanzbehandlung des 18. Jahrhunderts`; instruction `Jede Dissonanz zwischen den beiden Stimmen begründen. Auf jeder Zählzeit darf sie sich schrittweise auflösen, als Durchgangsnote, Wechselnote, Vorschlag, Vorhalt oder aufwärts aufgelöster Vorhalt. Außerhalb der schweren Zählzeit darf sie eine abspringende Nebennote oder eine Antizipation sein. Sie darf zu einer doppelten Wechselnote gehören oder zum Akkord: ein Tritonus, oder eine Quarte oder Septime zwischen Tönen, die beide im Sprung erreicht und verlassen werden.`; default `Diese Dissonanz schrittweise auflösen oder sie zu einer abspringenden Nebennote oder Antizipation außerhalb der schweren Zählzeit, zum Teil einer doppelten Wechselnote oder zu einem Intervall des Akkords machen.`
- guides: `eighteenth_century_counterpoint` `Zwei Stimmen im freien Kontrapunkt des 18. Jahrhunderts komponieren, wie in Bachs zweistimmigen Inventionen: Notenwerte bis zur Zweiunddreißigstel, Dissonanzen auf schweren wie auf leichten Zählzeiten, wo immer sie sich auflösen, und eine authentische Kadenz am Schluss.`; `eighteenth_century_melody` `Jede Stimme in Notenwerten von der Ganzen bis zur Zweiunddreißigstel schreiben, punktierte und übergebundene Noten dem Takt gemäß setzen und auf der Tonika schließen.`; `eighteenth_century_harmony` `Zwei Stimmen gemeinsam schreiben, jede Dissonanz zwischen ihnen als harmoniefremden Ton oder als Akkordton begründen und mit einer authentischen Kadenz schließen.`

**fr**

- rhythm: name `valeurs de notes du XVIIIe siècle`; instruction `Écrire en rondes, blanches, noires, croches, doubles croches et triples croches, pointées ou liées selon les besoins de la ligne. Commencer une note pointée ou liée sur un temps au moins aussi fort que celui de la note plus brève qui la suit.`; default `N'employer que des valeurs de la ronde à la triple croche, avec un seul point au plus, et commencer une note pointée ou liée sur un temps au moins aussi fort que celui de la note plus brève qui la suit.`
- cadence: name `cadence parfaite`; instruction `Conclure par une cadence parfaite : la voix inférieure va du cinquième degré à la tonique tandis que la voix supérieure rejoint la tonique par degré conjoint depuis le deuxième degré ou la sensible.`; default `Conclure par une cadence parfaite : mener la voix inférieure du cinquième degré à la tonique sous une voix supérieure qui rejoint la tonique par degré conjoint depuis le deuxième degré ou la sensible, et n'ajouter ensuite que des notes de l'accord de tonique.`; unraised `Hausser la sensible pour qu'elle monte d'un demi-ton vers la tonique.`
- dissonance: name `traitement de la dissonance au XVIIIe siècle`; instruction `Justifier chaque dissonance entre les deux voix. Sur n'importe quel temps, elle peut se résoudre par degré conjoint, comme note de passage, broderie, appoggiature, retard ou retard ascendant. Hors du temps fort, elle peut être une échappée ou une anticipation. Elle peut appartenir à une double broderie, ou à l'accord : un triton, ou une quarte ou une septième entre des notes atteintes et quittées par saut.`; default `Résoudre cette dissonance par degré conjoint, ou en faire une échappée ou une anticipation hors du temps fort, l'élément d'une double broderie, ou un intervalle de l'accord.`
- guides: `Composer deux voix dans le contrepoint libre du XVIIIe siècle, comme dans les inventions à deux voix de Bach : des valeurs de notes jusqu'à la triple croche, des dissonances sur les temps forts comme sur les temps faibles pourvu qu'elles se résolvent, et une cadence parfaite pour conclure.`; `Écrire chaque ligne en valeurs de notes de la ronde à la triple croche, en plaçant les notes pointées et liées selon la mesure, et conclure sur la tonique.`; `Écrire deux lignes ensemble, en justifiant chaque dissonance entre elles comme note étrangère ou comme note de l'accord, et conclure par une cadence parfaite.`

**it**

- rhythm: name `valori di nota del Settecento`; instruction `Scrivere in semibrevi, minime, semiminime, crome, semicrome e biscrome, puntate o legate secondo le esigenze della linea. Iniziare una nota puntata o legata su un tempo forte almeno quanto quello della nota più breve che la segue.`; default `Usare solo valori dalla semibreve alla biscroma, con non più di un punto, e iniziare una nota puntata o legata su un tempo forte almeno quanto quello della nota più breve che la segue.`
- cadence: name `cadenza perfetta`; instruction `Chiudere con una cadenza perfetta: la voce inferiore va dal quinto grado alla tonica mentre la voce superiore raggiunge la tonica per grado congiunto dal secondo grado o dalla sensibile.`; default `Chiudere con una cadenza perfetta: condurre la voce inferiore dal quinto grado alla tonica sotto una voce superiore che raggiunge la tonica per grado congiunto dal secondo grado o dalla sensibile, e non aggiungere poi che note dell'accordo di tonica.`; unraised `Innalzare la sensibile, così che salga di un semitono alla tonica.`
- dissonance: name `trattamento della dissonanza nel Settecento`; instruction `Giustificare ogni dissonanza tra le due voci. Su qualsiasi tempo può risolvere per grado congiunto, come nota di passaggio, nota di volta, appoggiatura, ritardo o ritardo ascendente. Fuori dal tempo forte può essere una nota di sfuggita o un'anticipazione. Può appartenere a una doppia nota di volta, o all'accordo: un tritono, oppure una quarta o una settima tra note raggiunte e lasciate per salto.`; default `Risolvere questa dissonanza per grado congiunto, oppure farne una nota di sfuggita o un'anticipazione fuori dal tempo forte, parte di una doppia nota di volta o un intervallo dell'accordo.`
- guides: `Comporre due voci nel contrappunto libero del Settecento, come nelle invenzioni a due voci di Bach: valori di nota fino alla biscroma, dissonanze sui tempi forti come su quelli deboli purché risolvano, e una cadenza perfetta per chiudere.`; `Scrivere ogni linea in valori di nota dalla semibreve alla biscroma, collocando le note puntate e legate secondo il metro, e chiudere sulla tonica.`; `Scrivere due linee insieme, giustificando ogni dissonanza tra di esse come nota estranea o come nota dell'accordo, e chiudere con una cadenza perfetta.`

**es**

- rhythm: name `valores de nota del siglo XVIII`; instruction `Escribir en redondas, blancas, negras, corcheas, semicorcheas y fusas, con puntillo o ligadas según lo pida la línea. Comenzar una nota con puntillo o ligada en un tiempo al menos tan fuerte como el de la nota más breve que la sigue.`; default `Emplear solo valores de la redonda a la fusa, con no más de un puntillo, y comenzar una nota con puntillo o ligada en un tiempo al menos tan fuerte como el de la nota más breve que la sigue.`
- cadence: name `cadencia auténtica`; instruction `Concluir con una cadencia auténtica: la voz inferior va del quinto grado a la tónica mientras la voz superior alcanza la tónica por grado conjunto desde el segundo grado o la sensible.`; default `Concluir con una cadencia auténtica: llevar la voz inferior del quinto grado a la tónica bajo una voz superior que alcanza la tónica por grado conjunto desde el segundo grado o la sensible, y no añadir después más que notas del acorde de tónica.`; unraised `Elevar la sensible para que ascienda un semitono hacia la tónica.`
- dissonance: name `tratamiento de la disonancia en el siglo XVIII`; instruction `Justificar cada disonancia entre las dos voces. En cualquier tiempo puede resolver por grado conjunto, como nota de paso, bordadura, apoyatura, retardo o retardo ascendente. Fuera del tiempo fuerte puede ser una escapada o una anticipación. Puede pertenecer a una doble bordadura, o al acorde: un tritono, o una cuarta o una séptima entre notas alcanzadas y abandonadas por salto.`; default `Resolver esta disonancia por grado conjunto, o hacer de ella una escapada o una anticipación fuera del tiempo fuerte, parte de una doble bordadura o un intervalo del acorde.`
- guides: `Componer dos voces en el contrapunto libre del siglo XVIII, como en las invenciones a dos voces de Bach: valores de nota hasta la fusa, disonancias en tiempos fuertes y débiles siempre que resuelvan, y una cadencia auténtica para concluir.`; `Escribir cada línea en valores de nota de la redonda a la fusa, colocando las notas con puntillo y ligadas según el compás, y concluir en la tónica.`; `Escribir dos líneas a la vez, justificando cada disonancia entre ellas como nota extraña o como nota del acorde, y concluir con una cadencia auténtica.`

**ru**

- rhythm: name `длительности XVIII века`; instruction `Писать целыми, половинными, четвертными, восьмыми, шестнадцатыми и тридцать вторыми, с точкой или залигованными, как требует линия. Начинать ноту с точкой или залигованную ноту на доле не слабее той, на которую приходится следующая за ней более короткая нота.`; default `Использовать только длительности от целой до тридцать второй не более чем с одной точкой и начинать ноту с точкой или залигованную ноту на доле не слабее той, на которую приходится следующая за ней более короткая нота.`
- cadence: name `автентическая каденция`; instruction `Заканчивать автентической каденцией: нижний голос идёт от пятой ступени к тонике, а верхний приходит к тонике поступенно от второй ступени или от вводного тона.`; default `Заканчивать автентической каденцией: вести нижний голос от пятой ступени к тонике под верхним голосом, который приходит к тонике поступенно от второй ступени или от вводного тона, и после неё добавлять только звуки тонического трезвучия.`; unraised `Повышать вводный тон, чтобы он поднимался в тонику на полутон.`
- dissonance: name `трактовка диссонансов в XVIII веке`; instruction `Объяснять каждый диссонанс между двумя голосами. На любой доле он может разрешаться поступенно: как проходящий тон, вспомогательный тон, аподжиатура, задержание или восходящее задержание. Вне сильной доли он может быть брошенным вспомогательным тоном или предъёмом. Он может входить в двойной вспомогательный тон или в аккорд: тритон либо кварта или септима между звуками, каждый из которых взят и оставлен скачком.`; default `Разрешать этот диссонанс поступенно либо делать его брошенным вспомогательным тоном или предъёмом вне сильной доли, частью двойного вспомогательного тона или интервалом аккорда.`
- guides: `Сочинять два голоса в свободном контрапункте XVIII века, как в двухголосных инвенциях Баха: длительности вплоть до тридцать второй, диссонансы на сильных и слабых долях, если они разрешаются, и автентическая каденция в конце.`; `Писать каждую линию длительностями от целой до тридцать второй, размещая ноты с точкой и залигованные ноты в согласии с метром, и заканчивать на тонике.`; `Писать две линии вместе, объясняя каждый диссонанс между ними как неаккордовый или аккордовый звук, и заканчивать автентической каденцией.`

The note-vocabulary sweep in `guide_strings_spec.rb` reads every rendered string in every locale; run it after each file.

### Step 9. Snapshots

- `spec/fixtures/style/corpus_fitness.json`: copy it aside first (copy, never `git stash`), regenerate with `bundle exec rake style:snapshot_corpus_fitness`, and diff. Expect 588 added rows (196 corpus entries for each of three new guides) and no changed row. A changed existing row stops the work. Read some of the new rows as melodies: the corpus is species exercises, so most end with a clausula vera and not a bass moving from the fifth degree, and `AuthenticCadence` should mark them; an exercise in whole and half notes passes the rhythm item. Predict against the tier means, as the sequence story's learnings say, not as a uniform drop.
- `spec/fixtures/style/english_strings.yml`: step 7.

### Step 10. CHANGELOG

Under `## [Unreleased]`, `### Added`, written from the final diff: the guides `eighteenth_century_counterpoint`, `eighteenth_century_melody`, and `eighteenth_century_harmony` and what they hold; `Style::Guidelines::EighteenthCenturyDissonanceTreatment` (the rule, the essential intervals, that a rest breaks a figure, Kennan's pages); `Style::Guidelines::AuthenticCadence`; `Style::Guidelines::AllowEighteenthCenturyRhythmicValues`; `DissonanceFigures#resolved_by_step?` and `#anticipation?`; the three closing fixtures; the corpus snapshot gaining its rows with none changed; the translations. Say that Roman-numeral analysis is not attempted. Nothing here is breaking against v24.0.0.

### Data model changes

None.

### Targeted commands

`bundle exec rspec` runs serially without coverage. Never assert on console output.

```bash
bundle exec rspec spec/head_music/style/guideline/dissonance_figures_spec.rb
bundle exec rspec spec/head_music/style/guidelines/eighteenth_century_dissonance_treatment_spec.rb spec/head_music/style/guidelines/authentic_cadence_spec.rb spec/head_music/style/guidelines/allow_eighteenth_century_rhythmic_values_spec.rb
bundle exec rspec spec/head_music/style/guides/eighteenth_century_melody_spec.rb spec/head_music/style/guides/eighteenth_century_harmony_spec.rb spec/head_music/style/guides/eighteenth_century_counterpoint_inventions_spec.rb
bundle exec rspec spec/head_music/style/guides/base_spec.rb spec/head_music/style/guides/composite_guide_spec.rb spec/head_music/style/guide_spec.rb spec/head_music/style/guide_strings_spec.rb spec/head_music/style/guide_item_strings_spec.rb spec/head_music/style/guide_species_diagonal_spec.rb
bundle exec rspec spec/head_music/notation/kern spec/head_music/notation/midi
bundle exec rspec spec/head_music/style spec/head_music/analysis spec/head_music/named spec/head_music_spec.rb
bundle exec rubocop -a lib spec
bundle exec rake validate   # judge by exit status
bundle exec rake            # coverage, once at the end
MUSESCORE_FIXTURES=1 bundle exec rake oracles
```

### Risks and open questions

- **The expectations come from a prototype of the same algorithm.** See the note under Approach. The scratch classes used `escape_tone?` and `double_neighbor_member?` as they are in the gem and wrote the step rule and the anticipation inside the guideline; step 1 moves those two into `DissonanceFigures`, which should change no result.
- **The tritone is never a fault.** Kennan gives it as an essential interval of dominant harmony, and in a diatonic exercise that is the only tritone there is. A student can still attack one by leap and leave it by leap with nothing marked. Checking that it resolves (the diminished fifth inward, the augmented fourth outward) is in none of the measurements: in the inventions the resolution is often carried by a broken chord.
- **"Reached and left by leap" stands in for "a chord tone".** It lets a fourth or a minor seventh between two broken chords pass, and it would let one pass in bad writing that leaps for no reason. It does not let a major seventh or a minor second pass.
- **A delayed resolution is loosely defined**: any later note a step away and consonant, by the second strong beat. In 3/8 only the downbeat is strong, so the deadline is two bars away.
- **`bass_voice?` decides which voice is the bass** from where the voices mostly lie. A passage whose voices cross for most of its length reads the wrong one.
- **Scale degrees are read against the flow's key signature.** A passage that ends in another key has no cadence the guideline can see.
- **`base_spec.rb` exempts two guides by key.** The exemption is the decision that this guide does not inherit the species cores; the two written-out lists are what keeps it from hiding a dropped rule.
- **Raw count against rate.** See Decision 8. If whole inventions are what BardTheory grades, a rate may serve better; it is one `fitness_denominator` and a change to what "cleanly" pins.
- **Translations are unreviewed**, as in the three stories before this one.

## Review

Reviewed 2026-11-28 at `e102d1da` by a reader who neither planned nor built the story. The diff is `git diff $(git merge-base main HEAD)`; nothing was uncommitted but the untracked scratch in `user-stories/tmp/`.

### Acceptance criteria

| Criterion | Verdict | Evidence |
| --- | --- | --- |
| Registered composite of two registered leaves, either voice, no cantus firmus | ✅ | `lib/head_music/style/guide.rb` (`GUIDE_CLASSES`, `COMPOSITE_MEMBERS`); `spec/head_music/style/guides/composite_guide_spec.rb`; both voices of seven Bach passages graded |
| `.with(bars: 8..12)` reaches the harmony leaf | ✅ | `lib/head_music/style/guides/eighteenth_century_harmony.rb:17`; `composite_guide_spec.rb` |
| Every guideline has a cited source; species cores not inherited | ⚠️ | Kennan's pages hold for every quotation (see below). One clause had no source: the parallel seconds and sevenths. A source was found and cited in review. `spec/head_music/style/guides/base_spec.rb` writes out both leaves |
| Nothing disqualifies | ✅ | 3,000 random passages through the composite: no exception from this branch, lowest fitness 0.47. A voice with no notes, or no companion, grades 0.0 at the gates, as it does under `free_species` |
| `AllowEighteenthCenturyRhythmicValues`, values and placement by the meter | ✅ | `allow_eighteenth_century_rhythmic_values.rb`; probed in 4/4, 6/8, 9/8, 4/2 |
| `EighteenthCenturyDissonanceTreatment`, each way of explaining a dissonance | ⚠️ | Every figure probed and correct but one: a note struck again read as an anticipation of itself (finding 1, fixed in review) |
| Essential intervals | ✅ | `ESSENTIAL_INTERVALS`; the instruction named fewer intervals than the code accepts (finding 3, fixed in review) |
| A rest breaks a figure; every voice that attacked is marked | ✅ | `Guideline::Phrases`; spec "rests" |
| `AuthenticCadence` | ✅ | `authentic_cadence.rb`; major, minor raised and unraised, 6/8, crossed voices, and a Picardy third after the arrival all probed |
| Implied harmony as far as two voices spell it | ✅ | as the criterion says; no chord is named |
| Strings in every locale, held by the guard | ✅ | `TAUGHT_LEAF_GUIDES` in `spec/head_music/style/guide_strings_spec.rb`; 65 strings read |
| Seven Bach passages, read through the gem's readers | ✅ | `spec/head_music/style/guide_eighteenth_century_inventions_spec.rb`; the three closing fixtures equal the Mutopia text note for note |
| "Cleanly" | ✅ | no rhythm mark, four named dissonance moments, cadence verdicts, 1.0 on the three closes |
| CHANGELOG entry | ✅ | `CHANGELOG.md:31-35` |

### Sources

- **Kennan.** Every quotation in a comment, a spec description, the CHANGELOG, and the story was found in the archive.org text, word for word. The running heads confirm pp. 12-34, 40, 42-48, and 64-72. Pages 45 and 68, which the implementer could only bracket, are confirmed: the scan joins those two heads to their chapter title on one line ("TWO-VOICE EXERCISES, 1:1, 2:1 45", "68 TWO-VOICE EXERCISES (CONCLUDED)"), and each quotation follows its head before the next.
- **The soprano in the cadence.** The sentence quoted from p. 27 asks only for V to I with the dominant in root position. The upper voice's arrival on the tonic has its source on the same page: of the last cadence in Example 16 Kennan says it has "a perfect authentic cadence at the end".

### Music theory, rule by rule

(a) **Parallel seconds and sevenths.** Kennan has no sentence on parallel dissonances; his pages on parallelism (19-20, 47, 64) speak only of octaves, unisons, and fifths. The clause does follow from his definition of an unessential interval, which "resolves to a harmony note or becomes harmonic itself as the other voice moves" (p. 30): in two sevenths in a row neither happens. A sentence that states the rule outright is Salzer and Schachter's, of two voices passing at once: "the species voices, being in note-against-note texture, must at all times be consonant with each other" (*Counterpoint in Composition*, p. 332, read on the page image). It is a strict-counterpoint source, and the clause is narrower than it, since Bach passes in parallel fourths. The rule is sound and is now cited (finding 2).

(b) **"Any tritone is essential."** It stands, as a measured simplification, and it is looser than Kennan in two ways a student can use. A tritone attacked and left by leap in both voices is unmarked. And a dissonance may "resolve" by step into a tritone and stop there: `e f2 f` over `C2 B,2` is unmarked, and so is a diminished fifth moving to a perfect fifth, which Kennan calls bad because "the dissonant diminished 5th is not resolved" (p. 20). Not fixed: the plan measured 136 unexplained moments in the inventions instead of 69 when the tritone must be explained, and a resolution check has to read broken chords. Logged.

(c) **Essential fourth, minor seventh, major second.** The code is Kennan's list (pp. 30, 32, 44) and is wider than his conditions. He allows the fourth "on a weak beat in a fast tempo or with a short time value" and the second and seventh "very rarely"; the code allows all three on a downbeat in half notes, so a bare six-four leapt into and out of is unmarked (`e2 g2|c'2 e2` over `C2 E2|G2 C2`). A note with no neighbor counts as leapt to and from, so a passage may open or close on a fourth or a ninth unmarked. The instruction said "a fourth or seventh" where the code takes a perfect fourth, a minor seventh, or a major second; the strings now say what the code does (finding 3). The width is logged as a judgment call.

(d) **An unresolved tied suspension marks only the other voice.** Confirmed: `e2 c2-|c2 g2|e4` over `C2 E2|D2 G,2|C4` marks the bass D and not the held C, though the C is the note that failed to resolve. It is what the criterion says. Graded as a pair the fault is always charged to someone; a consumer who grades one voice sees nothing in the voice that held. `FreeDissonanceTreatment` marks the suspension. Left as the criterion has it and logged.

(e) **The figures.** Appoggiatura, accented passing tone, retardation, weak anticipation, escape tone off the strong beat, and changing tones are each unmarked; an anticipation stronger than its note, an escape tone on a strong beat, a neighbor before a rest, and changing tones that do not return are each marked. One defect: a note struck again was read as an anticipation of its own next attack, so a repeated bass note excused any dissonance leapt into and out of above it (finding 1).

(f) **The cadence.** The definition is the perfect authentic cadence and behaves as stated in major and in minor; the unraised leading tone gets its own sentence. Invention 6 fails it for a different reason from the one recorded. Its bass does go from the fifth degree to the tonic, at bar 60, but the upper voice arrives there on the third degree, and two and a half bars of tonic figuration with neighbor notes follow: an imperfect cadence and a coda, not a bass that passes through the third. Also outside the definition, and logged: the leading tone suspended over the arrival and resolving a beat late.

### The Bach expectations

Each of the four moments was read in the score.

- **No. 1, 8:4:000 and 8:4:480.** Upper `d b c a` over lower `c8 d`: D5 and then C5 over C4 and then D4, in the dominant seventh of G. A limit of the rule: an essential seventh in lines that move by step.
- **No. 1, 21:4:240.** Upper `d c' f, b` over `g8 g,`: C5 over G3, resolving to B4 after the F4 of the lower strand. A limit of the rule: an appoggiatura whose resolution is delayed, which the guideline reads only of suspensions.
- **No. 4 opening, 17:3:240.** Upper `f g g8. f16` over `d bes c8 c,`: the last F4 anticipates the `f8` of bar 18. A fixture artifact.

None is a bug. The three closing fixtures were compared with a fresh download of the Mutopia text through a resolver written for this review: every pitch and duration of both voices agrees. No Humdrum text is in the diff.

### Findings

1. **A repeated note is read as an anticipation of itself.** `e b g2` over `C C C2` is unmarked where the same passage over a held `C4` marks the B. The bass C on beat 2 has the next C's pitch, that C is consonant, and it falls on a stronger beat, so `weak_anticipation?` excused the moment. An anticipation arrives from another pitch. Confirmed by probe.
2. **The parallel clause had no cited source.** See (a).
3. **The instruction and the code named different essential intervals.** See (c). Seven locale entries.
4. **The order-dependent failure is a defect in the gem, not in a spec.** `DiatonicInterval::Localization#table` reads `I18n.backend.translations`, which answers an empty table until the backend's first lookup. `spec/head_music_spec.rb` loads `lib/head_music.rb` again, `I18n.load_path +=` resets the backend, and when the two "tierce majeure" examples run next, before any lookup, they read nothing and fall back to English. It reproduces every time with `rspec spec/head_music_spec.rb spec/head_music/analysis/diatonic_interval/localization_spec.rb --order defined`. An application that adds to `I18n.load_path` after requiring the gem gets English interval names the same way. It predates this story (`a6c79094`).
5. **`DissonanceFigures`' class comment** has a line that runs past the wrap.

### Refactor

`FreeDissonanceTreatment` lost 42 lines to `VoicePairDissonance` and its spec file is untouched; the corpus snapshot adds 588 rows and changes none. `Phrases` and `Departure` are small objects the guideline and the figures delegate to. `VoicePairDissonance` is a mixin, as `FigurePlacement` beside it already is.

### Translations and specs

The 65 strings read as grammatical in each language and use the established terms: `Vorhalt`, `Wechselnote`, `Durchgangsnote`, `abspringende Nebennote`; `retard`, `broderie`, `appoggiature`, `échappée`, `cadence parfaite`; `ritardo`, `nota di volta`, `anticipazione`, `cadenza perfetta`; `retardo`, `bordadura`, `apoyatura`, `anticipación`; `задержание`, `предъём`, `апподжиатура`, `брошенный вспомогательный тон`. French keeps its no-break space before the colon. Two choices are logged for a native reader: German `Vorschlag` for the appoggiatura, where harmony texts say `freier Vorhalt`, and `Antizipation` beside the older `Vorausnahme`. No spec asserts console output, and each describes its rule with Kennan's page.

### Fixed in review

| Finding | Commit | What changed |
| --- | --- | --- |
| 4 | `b80f7727` | `Localization#table` asks the backend to load before reading it; an example resets the backend first and fails without the change |
| 1 | `a3e27ecc` | an anticipation must be reached from another pitch; two examples, the repeated bass and the same passage over a held note. No mark moves in the Bach passages or the corpus snapshot |
| 2 | `d77fcddf` | the parallel clause's comment, its example, and the CHANGELOG cite Kennan p. 30 and Salzer and Schachter p. 332 |
| 5 | `043bfc96` | the comment rewrapped |
| 3 | `86021c8c` | "a fourth, minor seventh, or major second" in en, en_GB, de, es, fr, it, and ru; English snapshot regenerated, two entries changed |

### Left as judgment calls

Logged in `user-stories/tmp/free-species-notes.md`, none blocking:

- the tritone is never a dissonance, so one may be leapt into and out of, and a dissonance may resolve into one (b)
- essential intervals on strong beats and long notes, and beside a missing neighbor (c)
- the held note of an unresolved suspension is unmarked (d)
- the cadence must be perfect: Invention 6's imperfect cadence with a coda, and a leading tone suspended over the arrival, are marked (f)
- an appoggiatura's resolution may not be delayed, only a suspension's (No. 1, bar 21)
- the thin melody leaf, and the raw count that gives No. 1's upper voice 0.236 for three marks in 238 notes: neither should be changed inside this story. The first waits on the background-craft follow-up; the second is a scoring decision shared with every dissonance guideline and should be settled before BardTheory grades whole inventions
- German `Vorschlag` and `Antizipation`
- pre-existing, found by the fuzzer and shared with `FreeDissonanceTreatment`: an interval with no quality (E♯2 against C♭5) raises `ActiveSupport::DelegationError` in the consonance classification

### Validation

Run at `86021c8c`, after the fixes.

- `bundle exec rake validate`: exit 0. RuboCop 1,513 files clean, no vulnerabilities, 20,379 examples and 0 failures, RubyCritic 83.28.
- `bundle exec rake spec`: exit 0. 20,379 examples, 0 failures; line coverage 99.79%, branch 95.42%.
- `MUSESCORE_FIXTURES=1 bundle exec rake oracles`: exit 0. 295 examples, 0 failures, 208 pending for oracles not set up on this machine.

Nothing blocks `finish`.

## Learnings

### What went well

- **Reporting which clause excused each dissonant moment of random passages** found three deviations from the plan that neither the constructed examples nor Bach showed. A guideline with half a dozen ways to excuse a fault hides a wrong excuse behind a right verdict; the per-clause readout of 1,200 random two-voice passages, read sample by sample, exposed them.
- **A freshly written Mutopia resolver checked the closing fixtures.** The relative-pitch converter from the imitation story loses ties and chords past the opening bars, so it is not enough for later excerpts. A new bar-by-bar resolver compared every pitch and duration with the kern the gem wrote, without touching Humdrum.

### What was surprising

- **When either voice may explain a dissonance, two voices in parallel dissonance explain each other.** With the chain-of-two passing rule, two parallel sevenths that then stepped to a consonance were unmarked, each read as a passing tone to another passing tone. The guard has to cover only seconds and sevenths: applied to every interval it marked parallel fourths that Bach writes between a neighbor and a passing bass.
- **Repeated notes fooled the figure predicates three separate ways.** A note struck again read as an anticipation of itself (found in review), a restruck note counted as a suspension with no consonant preparation, and a note reached by step and then repeated counted as leapt to, which made an unresolved seventh essential. Every predicate that looks at a neighbor note has to decide what a repeated pitch is.
- **`MelodicInterval#step?` counts an augmented second as a step.** Kennan's passing tone moves "by whole or half step", so `resolved_by_step?` refuses it. Other uses in this guideline (the approach to the cadence, the delayed resolution, "reached and left by leap") still use the looser test.
- **The order-dependent "tierce majeure" failure was a gem defect, not a spec leak.** `spec/head_music_spec.rb` loads the entry point again, `I18n.load_path +=` resets the backend, and `DiatonicInterval::Localization` read the empty translations table before any lookup. Implementation tried seeds and found nothing; `rspec spec/head_music_spec.rb <failing spec> --order defined` reproduced it every time. An application that adds to `I18n.load_path` after requiring the gem would have seen the same English fallback.
- **A guide's English strings, its translations, and the guide itself have to land in one commit.** The registry verifies every string at load, and the note-vocabulary sweep fails when a locale falls back to English note names, so the plan's separate strings and translations steps could not each be green.
- **RuboCop's `RSpec/SpecFilePathFormat` refused the planned spec path** for a spec that describes `Style::Guide`. It became `spec/head_music/style/guide_eighteenth_century_inventions_spec.rb`. Plan a spec's path from the class it describes.
- **Kennan's archive.org text seems to lack some running heads, but it doesn't.** For pp. 45 and 68 the head is joined to the chapter title on one line ("TWO-VOICE EXERCISES, 1:1, 2:1 45", "68 TWO-VOICE EXERCISES (CONCLUDED)"). Search for the chapter title before calling a page number unconfirmed.

### What to do differently next time

- **When a criterion says "every voice that attacked into it is marked", check who gets charged for a held note.** An unresolved tied suspension marks only the voice that moved under it, so a consumer grading the holding voice alone sees nothing. Say in the criterion which voice owns each fault.
- **Write each positive figure example so only one clause can excuse it.** Several of the plan's constructed examples passed for a second reason: anticipation and escape tones over a leaping bass were also essential sevenths, and a bass that stepped under a suspension resolved the dissonance on its own. Mutation found them; choosing a held or stepwise companion voice from the start avoids them.
