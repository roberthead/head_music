<!--
metadata:
  created_at:   2026-11-15T14:57:30-05:00
  activated_at: 2026-11-28T18:36:22-08:00
  planned_at:   2026-11-28T18:55:24-08:00
  finished_at:  2026-11-28T19:47:07-08:00
  updated_at:   2026-11-28T19:47:07-08:00
-->

# Story: Free Species with Imitation Guide

## Summary

AS a consumer of the gem grading imitative writing (BardTheory's Unit 10 `imitative-opening` exercise, and later its invention units)
I WANT the gem to find where one voice imitates another, and a guide that grades a two-voice passage that opens in imitation
SO THAT imitation is judged by analysis and not just stated in the exercise's instructions, and the same detection can later support inventions, canons, and sequences

## Acceptance Criteria

### Imitation detection (Analysis)

- `HeadMusic::Analysis::ImitationFinder` finds imitations within a flow, each a `HeadMusic::Analysis::Imitation` (finder and value, as `KeyFinder` and `KeyRegion` are). Each one reports:
  - the leading voice and its passage (start position, notes)
  - the following voice and its passage
  - the time delay between the two entries, as a length and in bars
  - the transposition, as a diatonic interval with its direction (and whether it is also exact by semitones, that is, real rather than tonal)
  - how the passage was changed, if at all: none, inversion, augmentation, or diminution, each pinned by a spec. Retrograde is not supported (see Decisions from planning); asking for it raises `ArgumentError` naming what is supported, and a spec pins that
  - how closely the follower matches: the share of intervals and of durations that match, so callers can set their own strictness
- Detection works at any transposition and any delay greater than zero. Restricting to the unison, octave, fifth, and fourth is a job for the guideline, not the detector
- Detection works between any two voices of a flow, not only a two-voice flow
- The finder accepts the same voice as leader and follower and reports where the voice restates itself, so [free-species-with-sequence-guide](../backlog/free-species-with-sequence-guide.md) builds on this matcher and does not write a second one
- A follower that changes a note at the head of the passage (a tonal answer) or inside it still counts as imitation, at a lower match score, as long as the rest of the passage matches. A follower that departs at the end is reported up to where it departs
- A minimum passage length in notes keeps a short coincidence from counting as imitation, and a passage that is one interval in one note value (a scale run, a repeated note) never counts, whatever its length. The default minimum is chosen and justified in the specs against the cantus firmus exercises already in the suite
- By default the finder reports one imitation per follower passage; every overlapping match stays available through a second method
- Detected against real repertoire: Bach's two-part inventions 1, 4, 8, and 10, read through the gem's own readers from the existing MusicXML fixture (No. 1, whole) and from new kern fixtures of the openings (Nos. 4, 8, 10), with the subject entries, delays, and intervals the scores show. The Humdrum encodings of the inventions are under copyright (Huron), so the kern fixtures are the gem's own, made from public-domain sources and checked against Humdrum without committing it

### Guideline and guide

- A guideline, `HeadMusic::Style::Guidelines::ImitativeOpening`, that grades an opening in imitation: the second voice enters with the first voice's opening material after a delay, while the first voice keeps going. A loose imitation lowers the grade in proportion to its match score; it never disqualifies. An imitation shorter than the detector's minimum, or one that starts after either voice's first note, also counts, at a lower grade
- The guideline marks both voices alike, as `ClausulaVera` does, so grading each voice in turn grades the passage
- The guideline is configured through `.with(...)`, with the same three settings as the sequence guideline in [free-species-with-sequence-guide](../backlog/free-species-with-sequence-guide.md), so an exercise can ask for, say, real imitation at the fifth after one bar:
  - `offset:` the rhythmic offset, meaning the delay between the two entries: a number of bars (`1`, `0.5`) or a rhythmic duration (`"half"`, `:dotted_half`), or any when unset
  - `kind:` `:real` (the follower copies the leader's intervals exactly, by semitones as well as by steps), `:free` (a tonal answer, or changes in interval or rhythm), or any when unset
  - `transposition:` the interval of imitation, or a list of them. The default is the unison, octave, fifth, and fourth; setting it wider (for example, imitation at the second for a canon exercise) is allowed, and `nil` accepts any
  - An imitation that misses a setting lowers the grade in proportion to how far it misses
- A registered composite guide, `free_species_with_imitation`, that is the free species guide plus the imitation guideline as a primary item. A composite holds guides and not items, so its members are `free_species_melody` and a new registered leaf, `free_species_with_imitation_harmony`, which is `FreeSpeciesHarmony` with `ImitativeOpening` added to its primary tier. The guide passes its configuration through to the guideline: `Guide.get("free_species_with_imitation").with(offset: 1, kind: :real, transposition: :perfect_fifth, bars: 8..12)`
- In every locale (en, de, es, fr, it, ru; en_GB only where its wording would differ from en): the instructions of both new guides and the name, instruction, and violations of `ImitativeOpening`, held by the `TAUGHT_LEAF_GUIDES` guard in `spec/head_music/style/guide_strings_spec.rb`. Guide display names stay derived from the key, as they are for every guide
- CHANGELOG entry under Unreleased

## Notes

### Depends on

[free-species-guide](../done/free-species-guide.md), finished. This guide adds a primary item to that one.

### Why build general detection now

BardTheory's exercise asks only for an imitative opening, but the backlog has more uses for it:

- Unit 11 (two-part inventions): finding subject and countersubject entries
- Unit 13 (sinfonias): three-voice expositions
- Sequences: a voice imitating itself at a new pitch level. BardTheory's Unit 10 story mentions a sequence exercise "once the gem can recognize a sequence"
- Canon: imitation that continues through the whole passage

The detector should not take on BardTheory's limits (two voices, the opening only, four intervals).

### Decisions from planning (2026-11-28)

The story's four open questions, each settled with what was measured. The measuring scripts are in `user-stories/tmp/imitation-prototype/` (untracked scratch; the plan does not depend on them).

1. **Retrograde is deferred.** Three reasons, none of them "it is rare". (a) Noise: a prototype that matched backwards reported 82 retrograde imitations of six or more notes across the fifteen inventions, after preferring a forward or inverted reading wherever one covered the same passage; 52 of them were figuration in a single note value, where a figure read backwards is the same figure inverted or shifted. (b) The result has no way to describe it: in a crab canon the two voices run at once and neither leads, so "delay" and "leader" have no meaning, and a follower that starts before the leader's passage ends is the usual case, not the exception. (c) Nothing asks for it: the guideline's three settings cannot select it and the sequence story does not use it. The transformations are a list the finder validates, as `ClausulaVera.with(forms:)` validates its cadence forms, so adding retrograde later is one entry and the reversal of a line.
2. **One imitation per follower passage by default, every match on request.** `ImitationFinder#imitations` keeps, for each stretch of a following voice, the longest match (then the unchanged one, then the nearest leader). `#candidates` returns every maximal match. Measured on Invention 1: 653 candidates, 35 after pruning, and the first four are the four subject entries of bars 1 to 3. The guideline reads `candidates`, because it applies its own preference (nearest the entries), and the sequence story needs the unpruned self-matches.
3. **Any delay greater than zero; no bar alignment.** Bach's own openings settle it: Invention 1 answers after half a bar, Invention 8 after one bar, Invention 4 after two, Invention 10 after one bar of 9/8. A rule of "whole bars only" would refuse the first. An exercise that wants a particular delay says so with `offset:`. The first voice must still be sounding somewhere under the answer ("while the first voice keeps going"); if it is not, the grade is discounted, not ended.
4. **"The opening" has no fixed end.** Neither "the first N bars" nor "the first imitation found". The guideline grades the imitation that begins nearest the two entries: each note either voice plays before its passage begins multiplies the fitness by `HeadMusic::PENALTY_FACTOR`. An imitation between the first note of each voice counts in full, one that begins a note late counts 0.618, and one that first appears in bar 9 counts for almost nothing. No cliff, and no number to choose. This also grades the accompanied opening (Invention 13, where the left hand plays one bass note before answering) as a near miss, not an absence.

Other decisions made while planning:

5. **Default minimum: six notes.** Measured on the 44 cantus firmus exercises in `spec/spec_helper.rb` (Fux, Salzer and Schachter, Schenker, Clendinning, Davis and Lybbert, first to fifth species), where nothing is imitated on purpose: at four notes, nine exercises show a match by chance (seven of them unchanged imitation); at five, three (one unchanged, Fux figure 23); at six, one, and it is an inverted diminution at 0.75 (Fux figure 33), with no unchanged match anywhere. Six is the shortest length at which chance stops producing plain imitation. The guideline asks the finder for four notes and scales the grade by length ÷ six, so a short imitation at the entry is a near miss.
6. **A changed ending shortens the passage; it does not lower the score.** The passage is what agrees. A changed note inside it is bridged, at a lower score, when at least three agreeing moves stand on each side. The criterion was reworded to say so.
7. **Rests are read through; ties are one note.** A voice is reduced by onsets: each note lasts until the next note begins, so a note followed by a rest matches the same note held. The readers already fold tied notes into one voice event.
8. **Transposition is compared by simple interval number, either direction.** A twelfth is a fifth, an eleventh a fourth, a fifteenth an octave. The guideline's default list (unison, octave, fifth, fourth) therefore accepts the dominant answer whether it lies a fifth above or a fourth below. Invention 10's answer is a perfect eleventh below.
9. **The guide's sentences do not state the configured settings.** A sentence such as "imitate at the fifth after one bar" would need interval and duration names declined in German and Russian. The exercise that sets the options states them. The guideline has three violation sentences: no imitation, a loose one, and one that misses a setting.
10. **Names.** `ImitationFinder` and `Imitation`, after `KeyFinder` and `KeyRegion`. `ImitativeOpening` for the guideline: it requires something, so it is neither `Avoid*` nor `No*`.

### Sources

- Bach, two-part inventions, Bach-Gesellschaft text. In the repository: `spec/fixtures/notation/music_xml/bach_invention_01.head_music.musicxml` (whole piece, the gem's render of `spec/fixtures/notation/lily_pond/bach_invention_01.ly`).
- Mutopia Project LilyPond sources for Nos. 4, 8, 10 (Allen Garvin, from the Bach-Gesellschaft; each header says `copyright = "Public Domain"`): `https://raw.githubusercontent.com/MutopiaProject/MutopiaProject/master/ftp/BachJS/BWV775/bach-invention-04/bach-invention-04.ly`, `.../BWV779/bach-invention-08/bach-invention-08.ly`, `.../BWV781/bach-invention-10/bach-invention-10.ly`. Written in an old LilyPond dialect the gem's reader refuses; they are the text to transcribe from, not files to parse.
- Humdrum encodings, for checking only: `https://raw.githubusercontent.com/humdrum-tools/inventions/master/kern/inven04.krn` (and `08`, `10`, `01`). "Copyright 1994, David Huron ... Rights to all derivative electronic formats reserved." The gem's kern reader reads all fifteen. Download them to a scratch directory outside the repository; never commit them or a file derived from them.

### Downstream

BardTheory's `imitative-opening` exercise stores its options beside the key `free_species_with_imitation` and calls `.with` again when it grades, since a configured composite has no key of its own. Every option value is a number, a string, or a list of strings, so the options survive a JSON column.

## Implementation Plan

### Approach

Reduce each voice to a line of moves (diatonic steps, semitones, time to the next onset), slide one line along another, and keep each stretch where the moves agree: that is the matcher, and it does not care whether the two lines are the same voice. `ImitationFinder` runs it over the voices of a flow and wraps each stretch as an `Imitation`. `ImitativeOpening` scores the imitation nearest the two entries, and a new harmony leaf carries it into a registered composite the way `free_species_harmony` carries `ClausulaVera`.

Build in this order, committing after each step: the analysis (steps 1 to 4), the fixtures and repertoire specs (5), the guideline (6), the guides and registry (7), the strings (8), the registry-wide specs and snapshots (9), CHANGELOG (10).

### Step 1. `ImitationFinder::Line`: a voice reduced to moves

New file `lib/head_music/analysis/imitation_finder/line.rb`, class `HeadMusic::Analysis::ImitationFinder::Line`.

- `Line.new(voice, meter_scale)`. `meter_scale` is `HeadMusic::Time::MeterScale.new(flow.conductor.meter_map)`, built once per flow by the finder; `meter_scale.subticks_at(position)` takes a `Content::Position` and answers absolute subticks, each bar counted in its own meter.
- `#notes`: one `Line::Note = Data.define(:voice_event, :index, :onset, :span, :entry)` per element of `voice.notes` (pitched events only: rests and unpitched events are not in the line; a chord is read by `voice_event.pitch`, its top pitch, as the melodic line reads it).
  - `index`: position in `voice.notes`.
  - `onset`: `meter_scale.subticks_at(voice_event.position)`, an Integer.
  - `span`: subticks from this onset to the next note's onset; for the last note, to its own `next_position`. This is the rule for rests: a note owns the silence after it, so `c z d` and `c2 d` are the same rhythm.
  - `entry`: true for the first note, and for a note the voice was silent before (the previous note's `next_position` is earlier than this note's `position`).
- `#moves`: one `Line::Move = Data.define(:steps, :semitones, :span)` per consecutive pair `(a, b)`: `steps = a.voice_event.pitch.steps_to(b.voice_event.pitch)` (signed diatonic steps; C4 to G3 is -3), `semitones = b.pitch.to_i - a.pitch.to_i`, `span = a.span`. Move `k` leads from note `k` to note `k + 1`.
- Ties need no rule: every reader folds a tied chain into one voice event with a tied `RhythmicDuration`, and `next_position` already covers it. Pin it with a spec all the same. Grace notes are not voice events and are ignored.

### Step 2. `ImitationFinder::Matcher`: where one line follows another

New file `lib/head_music/analysis/imitation_finder/matcher.rb`, class `HeadMusic::Analysis::ImitationFinder::Matcher`.

`Matcher.new(leader_line, follower_line, minimum_notes:, transformations:, duration_scales:)`, `#imitations` returns an Array of `Imitation`. It knows nothing of flows. Given the same `Line` object twice it compares the line with itself (the sequence seam).

For each transformation in `transformations` (`:none`, `:inversion`) and each `scale` in `duration_scales` (positive Rationals; 1 is unchanged, 2 augmentation, 1/2 diminution):

1. **Agreement.** Leader move `i` and follower move `j` agree when `follower.steps == sign * leader.steps` (`sign` is -1 for inversion, else 1) and `follower.span == leader.span * scale`. Both must hold: a move agrees or it does not.
2. **Alignments.** An alignment pairs leader move `i` with follower move `i - d` for one fixed `d`, with no insertions or deletions. Walk every `d` from `-(follower moves - 1)` to `leader moves - 1`. When the two lines are the same object, walk only `d < 0` (the follower passage starts on a later note than the leader passage); the passages may overlap, which is how a sequence appears.
3. **Runs.** Along one alignment keep a running score: start a run at an agreeing move with score 1; add 1 for each agreeing move and subtract 1 for each disagreeing one; remember the best score and the move where it was reached. Close the run when the score falls to 0, when it falls 3 below the best, or when the alignment ends. The passage is from the run's first move to the move of its best score. So a passage begins and ends on agreeing moves; one changed note (one or two disagreeing moves in a row) is bridged only when at least three agreeing moves stand on each side of it, and three disagreeing moves in a row always end it. After closing, continue scanning the same alignment from the next move.
4. **Minimum.** Keep the passage when it holds at least `minimum_notes - 1` agreeing moves. An exact imitation of `minimum_notes` notes qualifies; a bridged one must be longer.
5. **Variety.** Drop the passage when all its leader moves are the same `(steps, span)` pair: a scale run, a repeated note, a chain of thirds in one note value. Such a passage matches every other like it.
6. **Entry extension (the tonal answer).** A tonal answer changes a note at its head, which changes the first one or two intervals and would leave the passage starting a note or two late. So: look back from the passage's first move over at most two moves; if each of them keeps the rhythm (`follower.span == leader.span * scale`) and the follower note reached is an `entry`, extend the passage back to that note. Stop at the first move that breaks the rhythm or at the start of either line. The extended moves count as disagreeing in the shares.
7. **Order in time.** Keep the passage only when the follower's first onset is later than the leader's first onset. Simultaneous motion is not imitation.
8. **Repeated notes.** A passage whose steps are all zero is its own inversion; report it under `:none` only.

Build each kept passage as an `Imitation` (step 3) from the two note slices (`notes[first_move..last_move + 1]` of each line), the transformation, and the scale.

Cost: for voices of `m` and `n` notes, `m * n` move comparisons per transformation and scale, six sweeps by default. Invention 1 (238 and 217 notes, both directions) took under a second in the prototype. Compare Integers: keep `span` in subticks and multiply by the scale's numerator and denominator rather than building Rationals in the inner loop.

### Step 3. `Imitation`: the result

New file `lib/head_music/analysis/imitation.rb`, class `HeadMusic::Analysis::Imitation`, an immutable value built by the matcher from two equal-length arrays of `Line::Note`, `inverted:`, and `duration_scale:`.

| Method | Answers |
| --- | --- |
| `leader`, `follower` | the two `Content::Voice`s |
| `leader_notes`, `follower_notes` | frozen arrays of note events, equal in length |
| `length` | notes in each passage |
| `leader_position`, `follower_position` | `Content::Position` of each first note |
| `leader_end_position`, `follower_end_position` | `next_position` of each last note |
| `leader_index`, `follower_index` | index of each first note in its `voice.notes` |
| `lag` | `follower_index - leader_index`; for one voice against itself, the model's length in notes |
| `delay` | Rational, in whole notes: follower onset less leader onset, over `HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_WHOLE`. Comparable with `RhythmicDuration#fraction` |
| `delay_in_bars` | Rational: `delay` over the length of the leader's entry bar, `meter.counts_per_bar * meter.count_unit.fraction` for `leader_position.meter` |
| `transposition` | `DiatonicInterval` between the leader's and follower's notes at the first agreeing move, so a tonal answer reports the level of its body |
| `transposition_direction` | `:ascending`, `:descending`, or `:none`, the follower against the leader at that same pair (the words `MelodicInterval#direction` uses) |
| `inverted?`, `duration_scale` | the transformation and the Rational scale |
| `augmented?`, `diminished?` | `duration_scale > 1`, `< 1` |
| `changes` | a frozen array drawn from `:inversion`, `:augmentation`, `:diminution`; empty when unchanged |
| `unchanged?` | `changes.empty?` |
| `interval_match` | Float: share of moves whose steps agree (after inversion) |
| `duration_match` | Float: share of moves whose spans agree (after scaling) |
| `exact_match` | Float: share of moves agreeing in steps, semitones, and span |
| `match` | `(interval_match + duration_match) / 2` |
| `real?` | `unchanged?` and every move exact. Compute from the counts, not from the Float |
| `kind` | `:real` or `:free` |
| `self_imitation?` | `leader.equal?(follower)` |
| `to_s` | one line: positions, length, delay, transposition, changes, shares |

For an inverted passage, `transposition` is still the interval between that pair of notes: the level the inversion starts from.

### Step 4. `ImitationFinder`: over a flow

New file `lib/head_music/analysis/imitation_finder.rb`, class `HeadMusic::Analysis::ImitationFinder`.

```ruby
MINIMUM_NOTES = 6
SMALLEST_MINIMUM = 3
TRANSFORMATIONS = %i[none inversion].freeze
DURATION_SCALES = [1, 2, Rational(1, 2)].freeze

def initialize(flow, minimum_notes: MINIMUM_NOTES, transformations: TRANSFORMATIONS, duration_scales: DURATION_SCALES)
def imitations                    # one per follower passage, between every ordered pair of different voices
def candidates                    # every maximal match between every ordered pair of different voices
def between(leader, follower)     # every maximal match for that pair; the same voice twice is allowed
```

- `initialize` raises `ArgumentError` for a transformation outside `TRANSFORMATIONS` ("ImitationFinder does not yet support retrograde; supported: none, inversion"), for `minimum_notes` below 3 (two moves are the least that can vary), and for a scale that is not positive.
- Lines are built once per voice and memoized; voices with fewer than two notes are skipped.
- `imitations` prunes `candidates`: drop a candidate when another candidate in the same following voice covers its follower passage (by note index, first and last) and is preferred. Preference: more notes; then unchanged before changed; then the shorter delay; then the earlier leader voice in `flow.voices`. Sort the result by follower onset, then leader onset.
- `lib/head_music.rb`: after `require "head_music/analysis/key_finder/key_path"` add, in this order, `head_music/analysis/imitation`, `head_music/analysis/imitation_finder`, `head_music/analysis/imitation_finder/line`, `head_music/analysis/imitation_finder/matcher`. Check that `head_music/time` and `head_music/content` are already loaded above that point; if `MeterScale` is not, the references are inside methods and resolve at call time.

**The seam for the sequence story.** `ImitationFinder.new(flow).between(voice, voice)` returns the voice's restatements of itself. A sequence is a self-imitation whose passages touch or overlap: `lag` is the model's length in notes, `transposition` the step of the sequence, and a run of `length` notes at lag `lag` holds `1 + (length / lag)` statements (the prototype reports `c d e f | d e f g | e f g a` as one self-imitation of 8 notes at lag 4, a major second up). `Line` and `Matcher` are the pieces a contrapuntal sequence would call directly. Nothing in this story restricts the pair of lines to different voices except `imitations` and `candidates`.

### Step 5. Fixtures and the repertoire specs

**Invention 1** is in the repository whole: `spec/fixtures/notation/music_xml/bach_invention_01.head_music.musicxml`, read with `HeadMusic::Notation::MusicXML.parse`. Two voices, 238 and 217 notes, the upper first.

**Inventions 4, 8, and 10** need kern fixtures of their openings:

- `spec/fixtures/notation/kern/bach_invention_04_opening.krn`: bars 1 to 8 (D minor, 3/8; 42 and 24 notes)
- `spec/fixtures/notation/kern/bach_invention_08_opening.krn`: bars 1 to 9 (F major, 3/4; 87 and 76 notes)
- `spec/fixtures/notation/kern/bach_invention_10_opening.krn`: bars 1 to 5 (G major, 9/8; 44 and 35 notes)

How to make them, so that no copyrighted encoding enters the repository:

1. In a scratch directory outside the repository, transcribe those bars of both hands from the Mutopia sources (see Sources) into ABC with `V:upper` and `V:lower`, notes and rests only (no ornaments, no beams), and parse with `HeadMusic::Notation::ABC.parse`. ABC is the quickest of the gem's readers to write by hand.
2. Write the fixture with `File.write(path, flow.to_kern)`. The fixture is then the gem's own encoding of a public-domain text. Make sure it ends with a newline.
3. Check it against Humdrum: download `inven04.krn`, `inven08.krn`, `inven10.krn` to the scratch directory, parse each with `HeadMusic::Notation::Kern.parse`, and compare, voice by voice, `[position.to_s, pitch.to_s, rhythmic_duration.to_s]` for every note that starts in the fixture's bars. They must be equal. A difference is a transcription error or an edition difference: resolve it against the Mutopia text and record any real difference in the spec's header comment. Do not copy from the Humdrum file.
4. The spec reads each fixture with `HeadMusic::Notation::Kern.parse(File.read(path))`.

Pick the voices in the specs by entry order (`flow.voices.min_by { |voice| voice.notes.first.position }` leads), not by index.

New spec `spec/head_music/analysis/imitation_finder_inventions_spec.rb`, with a header comment giving each fixture's source as `lily_pond_invention_fixture_spec.rb` does. The facts below were read off the Humdrum encodings through the gem's kern reader with the prototype, and Invention 1 again from the MusicXML fixture. If the built finder disagrees, look at the score before touching the expectation.

| Invention | Leader passage | Follower passage | Notes | `delay` | `delay_in_bars` | `transposition`, direction | Shares | Kind |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1, C major, 4/4 | upper, 1:1:240 to 1:3:480 | lower, 1:3:240 to 2:1:480 | 8 | 1/2 | 1/2 | perfect octave, descending | 1.0, 1.0 | real |
| 4, D minor, 3/8 | upper, 1:1:000 to 4:1:000 | lower, 3:1:000 to 6:1:000 | 15 | 3/4 | 2 | perfect octave, descending | 1.0, 1.0 | real |
| 8, F major, 3/4 | upper, 1:1:480 to 7:2:000 | lower, 2:1:480 to 8:2:000 | 60 | 3/4 | 1 | perfect octave, descending | 1.0, 1.0 | real |
| 10, G major, 9/8 | upper, 1:1:000 to 3:2:000 | lower, 2:1:000 to 4:2:000 | 18 | 9/8 | 1 | perfect eleventh, descending | 16/17, 1.0 | free |

Leader pitches, for the note assertions:

- No. 1: `C4 D4 E4 F4 D4 E4 C4 G4`
- No. 4: `D4 E4 F4 G4 A4 B♭4 C♯4 B♭4 A4 G4 F4 E4 F4 A4 D5`
- No. 8 (first eight of sixty): `F4 A4 F4 C5 F4 F5 E5 D5`; it is a canon at the octave for six bars
- No. 10: leader `G4 B4 D5 B4 G4 D5 B4 G4 G5 F♯5 D5 A5 F♯5 D5 A5 F♯5 D5 G5`, follower `D3 F♯3 A3 F♯3 D3 A3 F♯3 D3 C4 B3 G3 D4 B3 G3 D4 B3 G3 C4`. The one changed interval is the leap after the eighth note: an octave up in the leader (G4 to G5), a seventh up in the answer (D3 to C4)

Examples:

- For each of the four: the first of `imitations` is the row above (positions, length, `delay`, `delay_in_bars`, `transposition.name`, `transposition_direction`, `interval_match`, `duration_match`, `kind`, and the leader pitches).
- Invention 1, whole piece: the first four of `imitations` are the four entries of bars 1 to 3: upper 1:1:240 answered by lower 1:3:240 (8 notes, octave below); lower 1:3:240 answered by upper 2:1:240 (8 notes, perfect twelfth above, real); upper 2:1:240 answered by lower 2:3:240 (7 notes, octave below); lower 2:3:240 answered by upper 3:1:240 with `changes == [:inversion]` (7 notes; bar 3 is the subject inverted). Each has `delay` 1/2.
- Invention 1: `candidates.length` is greater than `imitations.length` (653 against 35 in the prototype; assert the inequality and that every imitation is among the candidates, not the numbers).
- Invention 4: the second imitation is the upper voice answering the lower: leader 3:1:000, follower 5:1:000, 13 notes, perfect fifteenth above, real, `delay_in_bars` 2.
- Invention 10 is found with `transposition.simple_number == 4`.

### Step 6. `ImitativeOpening`: the guideline

New file `lib/head_music/style/guidelines/imitative_opening.rb`, class `HeadMusic::Style::Guidelines::ImitativeOpening < HeadMusic::Style::Guideline`. Model the class on `clausula_vera.rb`: `companion` is `cantus_firmus` (the other voice), an eager `.with`, and an instance `violation_key` that names the branch found.

**Configuration.**

```ruby
DEFAULT_TRANSPOSITIONS = [1, 4, 5, 8].freeze   # simple interval numbers
KINDS = %i[real free].freeze
MINIMUM_NOTES = 4                               # what the guideline asks the finder for

def self.with(offset: nil, kind: nil, transposition: DEFAULT_TRANSPOSITIONS, **options)
  super(**settings(offset: offset, kind: kind, transposition: transposition), **options)
end
```

`settings` normalizes and validates, and the instance calls it on its own `options` too, because the spec helper `assess(guideline, voice, **config)` builds a `GuideItem` without going through `.with`:

- `offset`: nil; or a Numeric, a number of bars, stored as `value.to_r`, which must be positive; or anything `HeadMusic::Rudiment::RhythmicDuration.get` reads (`"half"`, `:dotted_half`, a duration), stored as the `RhythmicDuration`. `RhythmicDuration.get("zzz")` returns nil: raise `ArgumentError` naming the value.
- `kind`: nil or one of `KINDS` (a String is converted); anything else raises.
- `transposition`: nil for any; or one value or a list, each an Integer from 1 to 8, a `DiatonicInterval`, or an interval name (`"perfect fifth"`, `:perfect_fifth`, `"P5"`). Stored as a sorted, unique array of simple numbers. `DiatonicInterval.get` is not safe on bad input (`get(:fifth)` answers a fourth, `get("zzz")` raises `NoMethodError`), so accept a name only when it equals the parsed interval's `name` or `shorthand` after turning underscores into spaces, and raise `ArgumentError` otherwise.
- `self.template_values(_config) = {}`: the sentences interpolate nothing.

**Finding the opening imitation.** With `finder = HeadMusic::Analysis::ImitationFinder.new(flow, minimum_notes: MINIMUM_NOTES)`, take `finder.between(voice, companion) + finder.between(companion, voice)`, so either voice may lead, and score each candidate:

```text
score = match × length × lead_in × continues × offset × kind × transposition
```

- `match`: `imitation.match`.
- `length`: `[imitation.length / ImitationFinder::MINIMUM_NOTES.to_f, 1].min`.
- `lead_in`: `HeadMusic::PENALTY_FACTOR ** (imitation.leader_index + imitation.follower_index)`, the notes either voice plays before its passage.
- `continues`: 1 when some note of the leader voice sounds during the follower's passage (starts before `follower_end_position` and ends after `follower_position`), else `HeadMusic::PENALTY_FACTOR`.
- `offset`: 1 when unset. For bars, compare `delay_in_bars`; for a duration, compare `delay` with `duration.fraction`. The factor is the smaller over the larger, so half a bar where one was asked is 0.5 and so is two bars.
- `kind`: 1 when unset. For `:real`: `exact_match`, times `PENALTY_FACTOR` when the imitation is not `unchanged?`. For `:free`: 1 when the imitation's `kind` is `:free`, else `PENALTY_FACTOR`.
- `transposition`: 1 when unset or when `imitation.transposition.simple_number` is in the list. Otherwise `PENALTY_FACTOR ** steps`, where `steps` is the fewest diatonic steps from the simple number to a listed one, counting around the octave (a seventh is one step from an octave, a second one step from a unison).

The opening imitation is the candidate with the highest score. With none, the score is 0.

**Marks, fitness, wording.**

- `marks`: `[]` when `notes.empty?`, when there is no companion, or when the companion has no notes (the gates answer for those). `[]` when the score is 1. Otherwise one `HeadMusic::Style::Mark.for_all(marked_notes, fitness: score)`. `marked_notes` is the graded voice's passage in the opening imitation (`leader_notes` when it leads, `follower_notes` when it follows), or its first `ImitationFinder::MINIMUM_NOTES` notes when there is none. `fitness_denominator` stays 1, so the item's fitness is the score.
- A score of 0 is the fitness of an item among four primaries, averaged with the rest by `GuideAssessment#rubric_fitness`; it lowers the guide's grade and ends nothing.
- `violation_key` (instance): `violations.default` when no imitation was found; `violations.loose` when `match × length × lead_in × continues` is below 1; else `violations.missed_setting`. `self.violation_keys(config)` returns all three, so load-time verification renders each.
- Both voices get the same score, because the candidates are the same whichever voice is graded.

### Step 7. The guides and the registry

- New file `lib/head_music/style/guides/free_species_with_imitation_harmony.rb`:

  ```ruby
  class HeadMusic::Style::Guides::FreeSpeciesWithImitationHarmony < HeadMusic::Style::Guides::FreeSpeciesHarmony
    def self.items_by_tier(bars: nil, offset: nil, kind: nil,
      transposition: HeadMusic::Style::Guidelines::ImitativeOpening::DEFAULT_TRANSPOSITIONS)
      inherited = super(bars: bars)
      normalize(
        gate: inherited[:gate],
        primary: [
          *inherited[:primary],
          HeadMusic::Style::Guidelines::ImitativeOpening.with(offset: offset, kind: kind, transposition: transposition)
        ],
        secondary: inherited[:secondary]
      )
    end
  end
  ```

  The keyword signature is what `CompositeGuide#with` reads (`option_names`) to route `offset:`, `kind:`, `transposition:`, and `bars:` here and `dotted_rhythms:` to the melody guide. All four keywords default, so the registry can build the unconfigured guide. A class comment says what the guide adds and why it is a leaf (a composite holds guides, not items).
- `lib/head_music/style/guide.rb`: add `HeadMusic::Style::Guides::FreeSpeciesWithImitationHarmony` to `GUIDE_CLASSES` after `FreeSpeciesHarmony`, and `"free_species_with_imitation" => %w[free_species_melody free_species_with_imitation_harmony]` to `COMPOSITE_MEMBERS`.
- `lib/head_music.rb`: require `head_music/style/guidelines/imitative_opening` in the alphabetical guideline list (it needs only `Guideline` and the analysis files, which load earlier) and `head_music/style/guides/free_species_with_imitation_harmony` after `free_species_harmony`, before `head_music/style/guide`.

### Step 8. Strings

Use the Edit tool on the YAML files, not a shell script. French entries take a literal no-break space (U+00A0) before a colon, as the existing `fr.yml` entries do. No en_GB entry is needed: none of these sentences names a note value or a neighbor tone.

`lib/head_music/locales/en.yml`, under `head_music.style.guidelines`:

```yaml
imitative_opening:
  name: "Imitative opening"
  instruction: "Open in imitation: let one voice begin alone, then bring in the other with the same opening while the first continues."
  violations:
    default: "Open in imitation: the second voice to enter should begin with the first voice's opening."
    loose: "Follow the leading voice more closely: begin the imitation on the entering voice's first note, and keep the leader's intervals and rhythm for longer."
    missed_setting: "Imitate at the interval, after the delay, and with the strictness asked for."
```

and under `head_music.style.guides`:

```yaml
free_species_with_imitation:
  instruction: "Compose two voices together in the techniques of the species, opening in imitation: one voice begins alone and the other enters with the same opening. No cantus firmus is given; you write both lines, mixing note values freely and treating every dissonance between them as its figure demands."
free_species_with_imitation_harmony:
  instruction: "Write two lines together with no cantus firmus, opening in imitation, explaining every dissonance between them, keeping their textures apart, and closing with the clausula vera."
```

Proposed translations of the guideline (review them as the translations story reviewed its own; the words for imitation are the established ones: `Imitation`, `imitation`, `imitazione`, `imitación`, `имитация`):

| Key | de | fr | it | es | ru |
| --- | --- | --- | --- | --- | --- |
| `name` | imitierender Beginn | entrée en imitation | inizio in imitazione | comienzo en imitación | имитационное начало |
| `instruction` | Imitierend beginnen: eine Stimme allein anfangen lassen und die andere mit demselben Anfang einsetzen lassen, während die erste weitergeht. | Commencer en imitation : faire entrer une voix seule, puis l'autre avec le même début, pendant que la première continue. | Iniziare in imitazione: far entrare una voce da sola, poi l'altra con lo stesso inizio, mentre la prima prosegue. | Comenzar en imitación: hacer entrar una voz sola y después la otra con el mismo comienzo, mientras la primera continúa. | Начинать с имитации: один голос вступает один, затем другой вступает с тем же началом, пока первый продолжает. |
| `violations.default` | Imitierend beginnen: Die später einsetzende Stimme soll mit dem Anfang der ersten beginnen. | Commencer en imitation : la voix qui entre en second doit reprendre le début de la première. | Iniziare in imitazione: la voce che entra per seconda deve riprendere l'inizio della prima. | Comenzar en imitación: la voz que entra en segundo lugar debe retomar el comienzo de la primera. | Начинать с имитации: голос, вступающий вторым, должен повторить начало первого. |
| `violations.loose` | Der führenden Stimme genauer folgen: die Imitation mit dem ersten Ton der einsetzenden Stimme beginnen und Intervalle und Rhythmus der führenden Stimme länger beibehalten. | Suivre de plus près la voix qui mène : commencer l'imitation sur la première note de la voix qui entre et garder plus longtemps les intervalles et le rythme de la première. | Seguire più da vicino la voce che guida: iniziare l'imitazione dalla prima nota della voce che entra e mantenere più a lungo gli intervalli e il ritmo della prima. | Seguir más de cerca a la voz que guía: comenzar la imitación en la primera nota de la voz que entra y mantener durante más tiempo los intervalos y el ritmo de la primera. | Точнее следовать за ведущим голосом: начинать имитацию с первой ноты вступающего голоса и дольше сохранять интервалы и ритм ведущего. |
| `violations.missed_setting` | Im verlangten Intervall, nach dem verlangten Abstand und so streng wie verlangt imitieren. | Imiter à l'intervalle, après le délai et avec la rigueur demandés. | Imitare all'intervallo, dopo la distanza e con il rigore richiesti. | Imitar al intervalo, a la distancia y con el rigor que se piden. | Имитировать в заданный интервал, на заданном расстоянии и с заданной строгостью. |

The two guide instructions in each of the five locales: take that locale's existing `guides.free_species.instruction` and `guides.free_species_harmony.instruction` and add the imitation clause in the same voice, with the same words as the guideline (`imitierend beginnen`, `commencer en imitation`, `iniziare in imitazione`, `comenzar en imitación`, `начинать с имитации`). Drop the parenthesis about the guide's own name from the composite's sentence, as the English above does; `free_species` already carries it.

### Step 9. Registry-wide specs and snapshots

Registering two guides and one item moves pinned numbers. Change each deliberately:

- `spec/head_music/style/guide_spec.rb`: `all.length` and `keys.uniq.length` go from 33 to 35; add `free_species_with_imitation` and `free_species_with_imitation_harmony` to `published_keys`.
- `spec/head_music/style/guide_strings_spec.rb`: `guides.size` 33 to 35 and `items.size` 78 to 79; add `free_species_with_imitation_harmony` to `TAUGHT_LEAF_GUIDES` and `free_species_with_imitation` to the composites in `TAUGHT_GUIDES`; the canary `taught_template_keys.size` goes from 42 to 49 (five guideline keys and two guide instructions). Run it before adding the translations and confirm it fails on exactly those seven keys in each of the five locales.
- `spec/head_music/style/guides/base_spec.rb`: `harmonic_guides.length` 8 to 9; add a `"free_species_with_imitation_harmony"` entry to the rules-held list, which is `free_species_harmony`'s list plus `ImitativeOpening`.
- `spec/head_music/style/guides/composite_guide_spec.rb`: add the new composite to `expected_members`; add examples that `Guide.get!("free_species_with_imitation").with(offset: 1, kind: :real, transposition: :perfect_fifth, bars: 8..12, dotted_rhythms: true)` routes each option to the member that takes it, keeps the registered display name and instruction, has a nil `key`, and that an unknown option still raises.
- `spec/head_music/style/guide_species_diagonal_spec.rb`: add `free_species_with_imitation` to the composites with no diagonal, with the reason in the comment (it sets no cantus firmus either).
- `spec/head_music/style/guide_item_strings_spec.rb`: add `["ImitativeOpening", {...}, "<the default violation>"]` to `GUIDE_ITEM_STRINGS` with the config the registered guide declares, then regenerate `spec/fixtures/style/english_strings.yml` with `bundle exec rake style:snapshot_english` and read the diff: only additions.
- `spec/fixtures/style/corpus_fitness.json`: capture a copy first, regenerate with `bundle exec rake style:snapshot_corpus_fitness`, and diff. Expect one added row per corpus entry for each of the two new guides (392 rows: the snapshot holds 196 entries for 33 guides today) and no changed row. A changed existing row stops the work. Read a few of the new rows: a cantus firmus exercise has no imitation, so its `free_species_with_imitation_harmony` grade should sit below its `free_species_harmony` grade wherever the gates pass.

### Step 10. CHANGELOG

Under `## [Unreleased]`, `### Added`, written from the final diff: `Analysis::ImitationFinder` and `Analysis::Imitation` (what is found, the default minimum and where it comes from, the transformations, that retrograde is not supported, the same-voice use); `Style::Guidelines::ImitativeOpening` and its three settings; the guides `free_species_with_imitation` and `free_species_with_imitation_harmony`; the corpus snapshot gaining its rows for the two guides with none changed; the translations. Nothing here is breaking.

### Data model changes

None. No content class changes; the new classes read flows.

### Tests

Build flows with `HeadMusic::Notation::ABC.parse` and `V:upper` / `V:lower`, as `spec/head_music/style/guidelines/clausula_vera_spec.rb` does. Each ABC line below was run through the prototype; the expected result follows it.

`spec/head_music/analysis/imitation_finder/line_spec.rb`:

- a note followed by a rest has the span of both; `c z d e` and `c2 d e` reduce to the same moves
- a tied note (`c2-|c2`) is one note with the whole span
- a chord is read by its top pitch
- `entry` is true for the first note and for the note after a rest, false elsewhere
- onsets across a meter change count each bar in its own meter

`spec/head_music/analysis/imitation_finder_spec.rb`:

- real imitation at the octave after one bar: upper `c2 d2|e f g2|a2 g2|f e d2|c4|]`, lower `z4|C2 D2|E F G2|A2 G2|F2 D2|C4|]`. Leader 1:1:000, follower 2:1:000, 8 notes, `delay` 1, `delay_in_bars` 1, perfect octave descending, both shares 1.0, `real?`, `changes` empty
- a tonal answer: upper `z4|z4|g2 c'2|e' d' c' b|a g a b|c'4|]`, lower `C2 G2|A G F E|D C D E|F2 D2|G2 G,2|C4|]`. The lower leads; the passage starts on each voice's first note (11 notes), `interval_match` 0.8, `duration_match` 1.0, `kind` `:free`, `transposition` a perfect twelfth ascending (the level of the body, not of the changed head)
- the entry extension needs the entry: the same answer with a note placed before it in the follower starts the passage later
- inversion: upper as in the first example, lower `z4|g2 f2|e d c2|B2 c2|d2 B2|c4|]`. `changes == [:inversion]`, 8 notes
- augmentation: upper `c d e f|d e c g|a g f e|d2 d2|c4|]`, lower `z4|C2 D2|E2 F2|D2 E2|C2 G2|C4|]`. `duration_scale` 2, `changes == [:augmentation]`, 8 notes. Diminution: the same two lines exchanged in time
- a rest inside the leader: upper `c z d e|f2 g2|a2 g2|f e d2|c4|]`, lower `z4|C2 D E|F2 G2|A2 G2|F2 D2|C4|]`. Found, 8 notes, real
- a changed note is bridged only with three agreeing moves on each side: one example that bridges (and scores below 1.0), and upper `c2 d2|e f g2|a2 g2|f e d2|c4|]` against lower `z4|C2 D2|E A G2|A2 G2|F2 D2|C4|]`, where only two agree before the change and nothing is found
- a changed ending shortens the passage and leaves the shares at 1.0
- the minimum: upper as in the first example, lower `z4|C2 D2|E F D2|C2 E2|F2 D2|C4|]` imitates four notes. Nothing at the default; found with `minimum_notes: 4`
- a scale run in one note value against another is not reported at any length
- simultaneous parallel motion (delay zero) is not reported
- any two voices: a three-voice flow reports imitations for each pair
- `imitations` keeps one per follower passage; `candidates` keeps the rest; every imitation is among the candidates
- one voice against itself: upper `c d e f|d e f g|e f g a|b2 c'2|]` with `between(voice, voice)` and `minimum_notes: 4` includes a self-imitation of 8 notes, `lag` 4, major second ascending, `self_imitation?`; and `imitations` never reports a voice against itself
- `transformations: [:retrograde]` raises `ArgumentError` naming the supported ones; `minimum_notes: 2` raises

`spec/head_music/analysis/imitation_spec.rb`: the value's arithmetic on one small flow: `delay` against `RhythmicDuration.get("whole").fraction`, `delay_in_bars` in 3/4, `lag`, `changes`, `kind`, `to_s`.

`spec/head_music/analysis/imitation_finder_corpus_spec.rb`, the justification of the default. Over the ten example groups (`fux_first_species_examples`, `clendinning_first_species_examples`, `davis_and_lybbert_first_species_examples`, `fux_second_species_examples`, `fux_third_species_examples`, `third_species_triple_meter_examples`, `fux_fourth_species_examples`, `fux_fifth_species_examples`, `salzer_schachter_fifth_species_examples`, `schenker_fifth_species_examples`; 44 flows), every ordered pair of voices:

- at the default minimum, no exercise holds an unchanged imitation
- at the default minimum, the only imitation of any kind is in Fux's chapter two figure 33, excluded by name with its reason (an inverted diminution of nine notes at 0.75, a second species line against its cantus firmus)
- it would catch a lower default: at `minimum_notes: 4`, more than five exercises hold one (nine in the prototype)
- a comment records the prototype's counts (9, 3, 1 exercises at four, five, six notes) and that six is the first length with no unchanged match

`spec/head_music/analysis/imitation_finder_inventions_spec.rb`: step 5.

`spec/head_music/style/guidelines/imitative_opening_spec.rb`:

- the first example above is adherent in both voices
- no imitation: both voices marked, fitness 0, the default sentence
- both voices carry the same fitness in every example (assert it once, on a loose one)
- a loose imitation scores its `match`; the tonal answer scores 0.9
- four imitated notes at the entry score 4/6
- a note before the answer in the follower multiplies by `PENALTY_FACTOR`; an imitation that first appears late scores near 0 but above it
- the leader stopping when the follower enters multiplies by `PENALTY_FACTOR`
- `offset: 1` on a one-bar delay is adherent; on a two-bar delay scores 0.5; `offset: "whole"` equals `offset: 1` in 4/4; `offset: 0.5` on a one-bar delay scores 0.5
- `kind: :real` on the tonal answer scores below `kind: nil`; `kind: :free` on a real imitation scores `PENALTY_FACTOR`
- `transposition:` default accepts octave, fifth, fourth, unison; imitation at the second scores `PENALTY_FACTOR`; `transposition: :major_second` accepts it; `transposition: nil` accepts anything
- the sentence chosen: default, loose, missed setting
- `.with` raises for an unknown kind, a non-positive offset, an unreadable duration, `:fifth` (not an interval name), and 9
- on the fixtures: adherent on Inventions 1, 4, and 8 in both voices; Invention 10 scores `(16/17.0 + 1) / 2`; Invention 1 with `offset: 1` scores 0.5 and with `offset: 0.5` is adherent
- for each factor, delete it and confirm an example fails (LEARNINGS: a negative example should break exactly one clause)

`spec/head_music/style/guides/free_species_with_imitation_harmony_spec.rb`: membership by tier (the four primaries; `BarCount` only with `bars:`); a passage with an imitative opening grades higher than the same passage with the answer rewritten, and the difference comes from `ImitativeOpening` alone; the unconfigured guide and each option.

Targeted commands (`bundle exec rspec` runs serially without coverage):

```bash
bundle exec rspec spec/head_music/analysis/imitation_finder_spec.rb spec/head_music/analysis/imitation_spec.rb spec/head_music/analysis/imitation_finder
bundle exec rspec spec/head_music/analysis/imitation_finder_corpus_spec.rb spec/head_music/analysis/imitation_finder_inventions_spec.rb
bundle exec rspec spec/head_music/style/guidelines/imitative_opening_spec.rb spec/head_music/style/guides
bundle exec rspec spec/head_music/style spec/head_music/analysis spec/head_music/named spec/head_music_spec.rb
bundle exec rubocop -a
bundle exec rake validate   # judge by exit status
bundle exec rake            # coverage, once at the end
```

### Risks and open questions

- **The numbers come from a prototype, not from the code to be written.** The expectations in step 5 and the corpus counts were measured with `user-stories/tmp/imitation-prototype/proto.rb`, which follows the algorithm of step 2. The entries, delays, and intervals were also read in the scores. If the built finder differs on a count that the plan says to assert only as an inequality, that is fine; if it differs on an entry, find out why.
- **Kern fixtures by hand.** Sixteenth-note bars are easy to mistype. The Humdrum comparison in step 5 is the guard; do not skip it, and do not commit the Humdrum files.
- **Chance imitation in a real piece.** Inventions are full of figuration, and `imitations` on a whole invention returns matches no analyst would list (35 on No. 1). That is what the shares and `length` are for; the specs assert the entries, not the absence of everything else.
- **Float fitness.** A score of exactly 1 must produce no mark. Every factor is 1 or 1.0 in the adherent case; compare counts where the plan says so and do not round.
- **Three or more voices.** The guideline grades the voice against `cantus_firmus` (the first other voice), as `ClausulaVera` and `IndependentTextures` do. The finder handles any number.
- **Whether a perfect imitation should be required to stay in the allowed transposition by direction** (a fifth above against a fourth above) is left open: the setting compares simple numbers only. If BardTheory needs "at the upper fifth", add a direction to the setting then.
- **Load order.** `Guide` builds the registry at require time; the new guideline and leaf must be required before `head_music/style/guide`, and the analysis files before the guideline.

## Review

Reviewed 2026-11-28 at `816ca505`, by an independent read of `git diff $(git merge-base main HEAD)`; fixes follow at `7828c7b7`, `292f98c4`, and `329745b8`. Nothing was uncommitted. Nothing blocks `finish`.

### Acceptance criteria

| Criterion | Verdict | Evidence |
| --- | --- | --- |
| `ImitationFinder` finds `Imitation`s; each reports leader and follower passages, delay as a length and in bars, transposition with direction and real or tonal, changes, and the two shares | ✅ | `lib/head_music/analysis/imitation.rb:12`, `imitation_finder.rb:16`; `spec/head_music/analysis/imitation_finder_spec.rb:18`, `imitation_spec.rb:21` |
| Inversion, augmentation, diminution each pinned; retrograde raises `ArgumentError` naming what is supported | ✅ | `imitation_finder_spec.rb:98`, `:106`, `:342` |
| Any transposition, any delay above zero | ✅ | `matcher.rb:129` (order in time); probed at the second, sixth, eleventh, and after two beats of 3/4 |
| Any two voices of a flow | ✅ | `imitation_finder.rb:44`; `imitation_finder_spec.rb:211` |
| The same voice as leader and follower | ✅ | `imitation_finder.rb:50`, `matcher.rb:84`; `imitation_finder_spec.rb:315`. See the seam below |
| A changed head (tonal answer) or inside still counts, lower; a changed ending shortens | ✅ | `matcher.rb:148` (entry), `matcher.rb:28` (run); `imitation_finder_spec.rb:54`, `:49` |
| Minimum length; a one-interval, one-value passage never counts; default justified against the cantus firmus exercises | ✅ after `7828c7b7` | A bridged change defeated the rule (finding 1). `matcher.rb:137`; `imitation_finder_corpus_spec.rb` |
| One imitation per follower passage by default; every match through a second method | ✅ | `imitation_finder.rb:39`, `:44` |
| Bach inventions 1, 4, 8, 10 with the entries, delays, and intervals the scores show; kern fixtures the gem's own, from public-domain sources | ✅ | Checked against the scores, below. `imitation_finder_inventions_spec.rb:47` |
| `ImitativeOpening` grades the opening; loose lowers in proportion and never disqualifies; short or late counts lower | ✅ | `imitative_opening.rb:93`; `imitative_opening_spec.rb:33` to `:121` |
| Marks both voices alike | ✅ | `imitative_opening_spec.rb:58` |
| `.with(offset:, kind:, transposition:)`; a miss lowers in proportion | ✅ | `imitation_settings.rb:97` to `:124`; `imitative_opening_spec.rb:123` to `:260` |
| Composite `free_species_with_imitation` and leaf `free_species_with_imitation_harmony`; options pass through | ✅ | `guide.rb:28`, `:59`; `composite_guide_spec.rb:216` |
| Strings in en, de, es, fr, it, ru under the `TAUGHT_LEAF_GUIDES` guard | ✅ | `guide_strings_spec.rb:94`, `:96` |
| CHANGELOG entry under Unreleased | ✅ | `CHANGELOG.md` |

### The Bach expectations, checked against the scores

The expectations came from the planning prototype, so the built finder agreeing with them proved little. Each was read again from the text:

- **No. 1** from `spec/fixtures/notation/lily_pond/bach_invention_01.ly`, bars 1 to 3. Subject C4 D E F D E C G, answered half a bar later an octave below; the answer departs on its ninth note (G3 to G2 against G4 to C5), so eight notes. The upper voice's bar 2 entry on G4 follows the lower voice's answer at the twelfth, exact to the semitone, for eight notes. The bar 2 answer on G3 and the inverted entry on A5 in bar 3 (A G F E G F A) are seven notes each, and G3 to A5 is a major sixteenth. All four as the spec has them.
- **Nos. 4, 8, 10** from the Mutopia LilyPond sources (Allen Garvin, Bach-Gesellschaft, `copyright = "Public Domain"`), downloaded again and read bar by bar against the gem's parse of each fixture: every pitch and duration of both hands agrees, in bars 1 to 8, 1 to 9, and 1 to 5. No. 4: fifteen notes answered at the octave after two bars, departing at bar 4 against bar 6 (G4 C♯5 E5 against E3 G3 C♯4); the upper voice's return in bar 5 keeps thirteen notes, as the lower voice turns to eighths. No. 8: a canon at the octave after one bar for sixty notes, breaking on the third eighth of bar 7 (D5) against bar 8 (C4). No. 10: eighteen notes at the eleventh below after one bar of 9/8, the octave leap G4 to G5 answered by the seventh D3 to C4, sixteen intervals of seventeen.
- **Provenance.** Each kern fixture is byte for byte what `Kern.parse(fixture).to_kern` writes, with two reference records (`COM`, `OTL`) and no beams, stems, or editorial records. No Humdrum file is tracked.

### Findings, fixed

1. **A bridged change defeated the one-interval rule** (`7828c7b7`). `c d e f a b c' d'` was reported as imitated by any plain scale, at four alignments and a match near 0.9: the skip gave the leader's passage a second interval, while every move the follower kept was one step in one note value. Repeated notes that left their pitch once were also reported a second time as their own inversion. Variety and self-inversion are now read from the agreeing moves. The Bach expectations did not move. The corpus counts did: at four notes 8 exercises (6 with an unchanged imitation), at five 2 (none unchanged; an exact inversion in Clendinning 9.4 and an exact inverted diminution in Fux figure 33), at six 1 (the loose 0.75 one). Fux figure 23's five-note "unchanged imitation" was such a bridged scale. Six is therefore justified as the shortest length at which nothing matches in full by chance, and the corpus spec, the constant's comment, and the CHANGELOG say that; decision 5 above records the planning numbers. Four rows of the pinned corpus moved, both voices of `fux_first_species_examples-12` on the two new guides, down by about 0.002.
2. **`offset: Float::INFINITY` raised `FloatDomainError`** from inside the settings (`292f98c4`). It now raises the `ArgumentError` the other unusable offsets raise.
3. **German and Italian said "after the distance"** in `violations.missed_setting` (`329745b8`): `nach dem verlangten Abstand`, `dopo la distanza`. Now `im verlangten Abstand` and `alla distanza`, as Spanish (`a la distancia`) and Russian (`на заданном расстоянии`) already had it.

### Findings, left as they are

Each is a judgment call, logged in `user-stories/tmp/free-species-notes.md`.

1. **The entry extension takes in two unrelated notes.** A follower that enters with two notes of its own in the leader's rhythm and then imitates is read as an imitation from its first note at 0.71 of the intervals; the guideline then scores it 0.86, where without the extension it would be two penalty factors (0.38). The reach of two moves is there for a changed second note, and it admits a changed first and second.
2. **Figuration matches figuration.** A trill answered by a trill is an imitation by the rule (two intervals), at more than one alignment. On a whole invention this is the noise planning expected.
3. **A simultaneous augmentation is not reported**, because the two passages begin together. A subject set against its own augmentation from the same beat is a real device.
4. **"Three agreeing moves on each side"** holds for a changed pitch, which changes two moves. A single changed move, as a changed ending duration inside a longer match, is bridged with two on each side.
5. **`named_interval` rescues `NoMethodError`** to survive `DiatonicInterval.get` on a word it cannot read. The cause is the interval parser; the rescue would also hide a real bug inside it.
6. **French `après le délai`.** Grammatical, but the usual phrase is `à la distance de`. Also `la voix qui mène`, `la voz que guía`, `la voce che guida`, and `ведущий голос` are plain words where each language has a term of art (antécédent, antecedente, proposta, пропоста); plain is defensible in a sentence a student reads.
7. **Header comments are longer than the house style**, on `ImitationFinder`, `Imitation`, `ImitativeOpening`, and `ImitationSettings`. Each explains a decision the specs cannot.

### The implementer's deviation: an unlisted interval costs at least one penalty factor

Right. Counting steps around the octave makes an octave no steps from a unison, so `transposition: 1` would have accepted an octave in full, and an exercise that asks for imitation at the unison means the unison. Probed: an octave with only the unison listed scores 0.618 with the missed-setting sentence; a unison with only the octave listed likewise.

### Scoring

Every discount is a factor between 0 and 1 and nothing ends the grade. An opening with no imitation scores 0 for the item; on `free_species_with_imitation_harmony` the same passage then grades 0.80 against 0.96 on `free_species_harmony`, and the composite 0.89. Fitness of exactly 1 produces no mark in each adherent case tried (octave, unison in stretto, inversion, augmentation, three voices).

### The same-voice seam, for the sequence story

Usable as it stands. `between(voice, voice)` on `c d e f | d e f g | e f g a` answers one self-imitation of eight notes at `lag` 4, a major second up, from which the statements are `1 + length / lag`. A two-statement sequence with a cadence, and a descending-fifths bass with a two-note model, are found the same way. What the sequence story has to add itself:

- choosing the model: the same sequence is also reported at each multiple of its lag (lag 8, a third up, four notes), and the story's "shortest model" rule picks among them;
- adjacency: a restatement after other material is reported too, so "statements follow directly" is `length >= lag`;
- contrapuntal sequences: `Line` and `Matcher` take two lines and know nothing of flows, but pairing two voices' self-imitations over the same span is new work;
- a model of two notes needs `minimum_notes: 3` and three statements.

### Performance

Measured in CPU time. `candidates` on the whole of Invention 1 (238 and 217 notes): 0.12 s at six notes, 0.15 s at four. The guideline on one voice of it: 0.38 s, because each voice's assessment builds its own finder and reads both directions. On a ten-bar exercise the guideline costs 1.7 ms a voice, and `free_species_with_imitation` 19 ms a voice against 17.5 ms for `free_species`. Not worth fixing now: a cache shared between the two voices would have to live on the flow, which is mutable, and the cost only shows on a whole piece. The seven new spec files run in about 7 s serially, most of it the four Invention 1 groups and the corpus.

### Specs

No assertion on console output. Compositions are built with ABC throughout. Each new behavior in this review failed its example before the fix.

### Validation

At `329745b8`:

- `bundle exec rake validate`: exit 0. 19900 examples, 0 failures; RuboCop clean on 1481 files; no vulnerabilities; RubyCritic 83.27, no D or F file.
- `bundle exec rake spec`: exit 0. 19900 examples, 0 failures; line coverage 99.78%, branch 95.39%.
- `bundle exec rake oracles`: exit 0. As the shell stood, 289 examples, 282 pending: no oracle that sweeps the kern fixtures had its tool configured. With `MUSESCORE_FIXTURES=1` (MuseScore 4 is installed): exit 0, 289 examples, 0 failures, 205 pending, and MuseScore reads the three new kern fixtures back as the pitches they sound. Still pending for want of a local file or tool: the MEI schema (`MEI_SCHEMA`), the MusicXML schema (`MUSICXML_XSD`), Verovio, and the three corpora.

## Learnings

### What went well

- **A throwaway prototype in `user-stories/tmp/` settled the four open questions with numbers before planning.** Candidate counts on Invention 1, retrograde noise across the fifteen inventions, and chance matches in the 44 cantus firmus exercises each decided a question that argument alone would not have. The plan then carried exact expectations into the specs.
- **Kern fixtures of copyrighted Humdrum encodings can be made clean.** The Humdrum inventions are Huron's, with derivative formats reserved, and Mutopia's public-domain LilyPond is in a dialect the gem's reader refuses. A small relative-pitch converter in the scratchpad turned the Mutopia text into ABC, the gem's kern writer wrote the fixture, and a note-by-note comparison against the Humdrum parse, kept outside the repository, checked it. The invention and sequence stories can extend these fixtures the same way.
- **A composite holds guides, not items, so adding one primary item to a guide takes a registered leaf.** `free_species_with_imitation_harmony` is `FreeSpeciesHarmony` plus `ImitativeOpening`, composed with `free_species_melody`. A third member guide holding only the item would have weighed it as much as all of harmony. The sequence guide will need the same shape.

### What was surprising

- **A prototype's expectations prove little when the built code agrees with them.** The plan's Bach entries, delays, and counts came from a prototype of the same algorithm, so a passing spec was circular. Only the review's bar-by-bar read of the scores (the LilyPond fixture for No. 1, a fresh download of the Mutopia sources for the others) made them evidence.
- **A bridged change let a scale run pass the variety rule.** The rule checked the leader's whole passage, and one bridged skip gave that passage a second interval while every move the follower kept was the same step. A rule about what a match contains has to read the agreeing moves, not the passage around them.
- **That fix falsified the reason for the default minimum.** With the bridged scale gone, five notes, not six, became the first length with no unchanged chance imitation. Six survived on a different reason (nothing matches in full), and the constant's comment, the corpus spec, and the CHANGELOG all had to be rewritten to say so.
- **Counting interval steps around the octave makes the octave zero steps from the unison.** The plan's transposition distance would have let `transposition: 1` accept an octave in full. An unlisted interval now costs at least one penalty factor.
- **`DiatonicInterval.get` is unsafe on bad input**, alongside the factories LEARNINGS already names: `get(:fifth)` answers a fourth, and `get("zzz")` raises `NoMethodError` from inside the parser. The settings accept a name only when it round-trips to the interval's `name` or `shorthand`, and still rescue `NoMethodError`, which the parser should fix by refusing the word.
- **Two value classes split along flog lines, not design lines.** `Imitation` reached flog 189 and was split into `Imitation::Passage`; `Matcher` became three classes in one file at 178. A result value with a dozen readers per side approaches RubyCritic's D at 200, so plan the split up front.
- **The delay of an imitation is "at the distance", not "after" it**: `im Abstand`, `alla distanza`, `a la distancia`, `на расстоянии`. The plan's German and Italian sentences read "after the distance". French still says `après le délai`, which is grammatical; the idiom is `à la distance de`.

### What to do differently next time

- **Mark plan expectations that a prototype produced, and check them against the score before writing the specs**, not in review.
- **When a fix moves a measured count, find every claim built on it.** The default's justification lived in a constant's comment, a corpus spec, a CHANGELOG line, and the story's decisions; only the first three are code.
- **Run `rubocop -a` on `lib` and `spec`, not the whole repository.** A bare run autocorrects the untracked prototype in `user-stories/tmp/`.
- **Run `rake oracles` with `MUSESCORE_FIXTURES=1` when adding fixtures to a directory other specs sweep.** Without the tools configured, every oracle over the kern fixtures was pending and the run exited 0, which proved nothing. A `musicxml.xsd` inside a local music21 clone is not the schema `MUSICXML_XSD` expects; it fails every example, old and new.
