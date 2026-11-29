<!--
metadata:
  created_at:   2026-11-15T15:20:00-05:00
  activated_at: 2026-11-28T19:48:23-08:00
  planned_at:   2026-11-28T20:18:58-08:00
  finished_at:  2026-11-28T21:26:58-08:00
  updated_at:   2026-11-28T21:26:58-08:00
-->

# Story: Free Species with Sequence Guide

## Summary

AS a consumer of the gem grading sequential writing (the sequence exercise BardTheory's Unit 10 story is waiting on, and later the episodes in its invention units)
I WANT the gem to find sequences in a passage, and a guide that grades a two-voice passage that must contain one
SO THAT a student's sequence is checked by analysis: is the pattern actually restated, at a consistent interval, in the way the exercise asked for

## Acceptance Criteria

### Sequence detection (Analysis)

- `HeadMusic::Analysis::SequenceFinder` finds sequences within a flow, each a `HeadMusic::Analysis::Sequence` (finder and value, as `ImitationFinder` and `Imitation` are). A sequence lies within one voice. Each one reports:
  - the model (the first statement): voice, start position, notes, and length
  - each later statement, its transposition from the one before it, and how closely it matches the model
  - the rhythmic offset: the time from one statement's start to the next, as a length and in bars
  - the step of the sequence (for example, down a second), as an interval with its direction. The statements of one sequence move by one step; where the step changes, the sequence ends
  - real or free: whether each statement copies the model's intervals exactly, by semitones as well as by steps (real), or only by scale steps or with changes (free)
  - whether it stays in the key of the flow or leads out of it
  - how closely the statements match the model, so callers can set their own strictness
- A model and one whole restatement, two statements in all, is enough to report a sequence
- The model is at least three notes long, holds at least two different pitches, and is the shortest pattern the passage repeats: six bars that restate one bar are six statements, not three statements of two bars. The specs pin this, because it decides whether a passage trips the overlong guideline
- A pattern restated at the unison or the octave is repetition, not a sequence. So a trill, an Alberti figure over one harmony, and repeated notes are not sequences; neither is a scale, nor a figure of two notes such as broken thirds
- **Melodic sequence:** one voice restates its own pattern immediately, at a new pitch level, and no other voice moves with it
- **Contrapuntal sequence:** another voice moves with the sequence: under each statement it plays what it played under the one before, moved by the same step, so the intervals between the voices recur (for example, a pattern in tenths over a descending bass, or over a bass falling by fifths). The result names the voices that move with it and the statements they share. The accompanying voice needs no pattern of its own, but one voice must have one: two plain scales in parallel, or an undecorated chain of suspensions, hold no sequence
- Statements must follow one another directly. A pattern repeated after unrelated material is imitation or recurrence, not a sequence
- From the third statement on, a last statement that is cut short still counts, at a lower match score, when it keeps at least half the model. A changed note inside a statement lowers its match score. A second statement that breaks off before it is whole leaves no sequence
- Detection works on any voice of a flow with any number of voices
- Detected against real repertoire: Bach's two-part inventions 1, 4, 8, and 10, read through the gem's own readers from the MusicXML fixture (No. 1, whole) and the kern fixtures (No. 8 as it is; Nos. 4 and 10 extended to bars 1 to 17 and 1 to 8), with the statements and intervals the scores show

### Guideline and guide

- A guideline, `HeadMusic::Style::Guidelines::SequentialPassage`, that requires a sequence in either voice, configured through `.with(...)` the way `ImitativeOpening` is:
  - `statements:` the minimum number of statements (default 3: a model and two restatements)
  - `offset:` the rhythmic offset between statements: a number of bars (`1`, `0.5`) or a rhythmic duration (`"half"`), or any when unset
  - `kind:` `:real`, `:free`, or any when unset
  - `transposition:` the step of the sequence as an interval or a list of them (for example, a second), or any when unset
  - `direction:` `:ascending` or `:descending`, or either when unset. With `transposition:` it says "down a second"
  - A sequence that falls short of a setting lowers the grade in proportion to how far it misses. No sequence at all scores the item zero, which lowers the guide's grade by that item's share. Nothing disqualifies
- A melodic sequence in one voice over a free bass earns full credit. A contrapuntal sequence is not required
- The guideline marks both voices alike, as `ImitativeOpening` does, so grading each voice in turn grades the passage
- A secondary guideline, `HeadMusic::Style::Guidelines::AvoidOverlongSequences`, lowers the grade of a voice for each statement of one of its sequences from the fourth on. Its spec cites Kennan (see Sources) for the limit of three
- A registered composite guide, `free_species_with_sequence`, that is the free species guide plus the sequence guideline as a primary item. A composite holds guides and not items, so its members are `free_species_melody` and a new registered leaf, `free_species_with_sequence_harmony`, which is `FreeSpeciesHarmony` with `SequentialPassage` added to its primary tier and `AvoidOverlongSequences` to its secondary. The guide passes its configuration through to the guideline: `Guide.get("free_species_with_sequence").with(statements: 3, offset: 1, transposition: :major_second, direction: :descending, bars: 8..12)`
- The guide's instruction says that it asks for a sequence on purpose, where the species guides have the student avoid one
- In every locale (en, de, es, fr, it, ru; en_GB only where its wording would differ from en): the instructions of both new guides and the name, instruction, and violations of `SequentialPassage`, held by the `TAUGHT_LEAF_GUIDES` guard in `spec/head_music/style/guide_strings_spec.rb`. `AvoidOverlongSequences` is secondary craft and stays English, as every secondary guideline does. Guide display names stay derived from the key, as they are for every guide
- CHANGELOG entry under Unreleased

## Notes

### Depends on

- [free-species-guide](../done/free-species-guide.md), finished: this guide adds to it
- [free-species-with-imitation-guide](../done/free-species-with-imitation-guide.md), finished: its matcher compares a line with itself, and `ImitationFinder#between(voice, voice)` answers where a voice restates itself. Sequence detection is built on `ImitationFinder::Line` and `ImitationFinder::Matcher` and writes no second matcher

### Decisions from planning (2026-11-28)

Measured with throwaway scripts in `user-stories/tmp/sequence-prototype/` (untracked scratch; the plan does not depend on them), which read the built `ImitationFinder`.

1. **The model is the shortest one, and the size test comes after that choice.** A passage that repeats every four notes also repeats every eight and every twelve, so only the shortest period is not arbitrary. It gives the most statements, which is what Kennan counts ("appearances of a pattern"), and a longer reading would let any overlong sequence escape the limit as fewer statements of a doubled model. Because the minimum size is tested on the model chosen, figuration whose period is two notes is refused; it is not read again as a four-note model. Among readings that overlap, the one with the most whole statements is kept, then the one covering the most notes, then the shorter model: the same sequence read at double its model always has fewer statements.
2. **A model of at least three notes.** Kennan calls the restated two-note figure in the motive of Invention 1 "not enough to qualify as a sequence" (p. 126). Salzer and Schachter's example of "so-called sequences" in a cantus firmus, Example 1-14 (p. 9), brackets groups of three tones (C F E, D G F). In the 88 voices of the species exercises in `spec/spec_helper.rb`, a two-note minimum reports 27 sequences in 24 voices, nine of them with three statements; three notes reports 17 in 14 voices, one of them with three statements and none with four. So two statements happen by chance in about one voice in six and three in about one in ninety, which is also the reason the guideline's default stays at three statements.
3. **One step per sequence.** The story allowed statements that move by changing intervals, with no step reported. Without one step the shortest-model rule has no answer: a model that is itself a figure and its restatement (a, a a third higher), restated a step lower, would read as four statements of the figure at changing intervals, and trip the overlong guideline, where it is two statements of the pair. A change of step ends the sequence, and the statement that changed it may begin another. In Invention 4 the left hand states its two-bar pattern at bars 11, 13, and 15, down a second and then down a fourth: bars 11 to 14 are the sequence.
4. **Two statements need a whole restatement.** Letting a second statement break off at three quarters of the model raised the species exercises from 14 voices with a sequence to 34, and at half to 39: a model and part of a restatement cannot be told from chance. From the third statement on, a cut-short last statement counts when it keeps at least half the model, at a match score lowered by what is missing.
5. **Unison and octave are repetition.** Kennan defines the sequence as a melodic element that "recurs on another scale step" (p. 15). Refusing them is what keeps out trills, Alberti figures over one harmony, and repeated notes. Scales are already refused by the matcher's rule that a passage of one interval in one note value never counts.
6. **Contrapuntal means another voice moves with the sequence.** The first design paired two voices' own sequences. It failed the story's own examples: under a pattern in tenths the bass is a plain descending scale, and a bass falling by fifths has a two-note model, so neither bass is a sequence by itself. The accompanying voice is therefore tested against the sequence's statements directly. Two plain scales (parallel tenths with no pattern, an undecorated 7–6 chain) hold no sequence: Salzer and Schachter call the suspension chain "the closest permissible approximation to the sequence in species counterpoint" (p. 84), an approximation and not a sequence, and reporting every parallel scale would be the false positive this story has to avoid.
7. **Harmonic sequences by root motion stay out, on a measured reason.** `Analysis::Sonority` names a chord from the pitches sounding. Over the 63 statements of the sequences found in the four fixtures, the pitches of both voices under a statement name a chord once; under half a statement 18 times in 126; under a quarter of one 38 times in 252. Two voices spell their harmony with passing and neighbor tones, so naming roots needs chord-tone reduction and a harmonic rhythm, which is the open question of [eighteenth-century-two-voice-counterpoint-guide](../backlog/eighteenth-century-two-voice-counterpoint-guide.md). The contrapuntal reading stands in for it.
8. **"Stays in the key" is read against the flow's key signature**: every note of the sequence is spelled in `flow.key_signature.spellings`. Reading a sequence's own notes for a letter spelled two ways fails a real sequence rising by whole steps (C D E, D E F♯, E F♯ G♯), which never spells a letter twice. A raised leading tone in minor reads as leaving the key.
9. **`direction:` is a fifth setting.** `ImitationSettings` compares the interval by simple number in either direction, which suits imitation (the dominant answer lies a fifth above or a fourth below) and cannot say "down a second". A sequence down a second and one up a second are different exercises.
10. **A loose statement costs credit only when the count falls short.** The statement count the guideline compares is the sum of the statements' match scores, the model counting one. Three exact statements, or four loose ones, meet `statements: 3`; three with the last cut to half score about 0.78. There is no separate closeness factor, so a third statement shortened for the cadence is not charged twice.
11. **Names.** `SequenceFinder` and `Sequence`, after `ImitationFinder` and `Imitation`. `SequentialPassage` for the guideline, beside `ImitativeOpening`: it requires something, so it is not `Avoid*`. `AvoidOverlongSequences` warns, so it is.

### Configuration precedent

`ImitativeOpening.with(offset:, kind:, transposition:)` and `Guides::FreeSpeciesWithImitationHarmony`, whose keyword signature is what `CompositeGuide#with` reads to route options to members. The registered key is the unconfigured guide, and an exercise that wants a specific sequence configures it and stores the options beside the key.

### Scope

- Two voices for the guide. The finder accepts any number of voices, since three-voice episodes come up in BardTheory Unit 13
- Harmonic sequences named by root motion (descending fifths, ascending 5–6) are out of scope: see decision 7
- A matching `AvoidSequences` guideline for the species guides is a possible follow-up
- Aldwell and Schachter's exception to the limit of three (a very short and simple pattern) is a reason to make the limit configurable later

### Sources

- **Kent Kennan, *Counterpoint: Based on Eighteenth-Century Practice*, 3rd ed.**, full text at archive.org, item `KentKennanCounterpoint` (`https://archive.org/download/KentKennanCounterpoint/Kent%20Kennan%20-%20Counterpoint_djvu.txt`). Page numbers are read from the running heads in that text, not from a page image.
  - Ch. "The Single Melodic Line", p. 16: "However, there is a limit to what sequence will justify. A feature that is actually objectionable rather than merely unusual will not become any more acceptable with restatement. Also, it is important to remember that too many consecutive appearances of a pattern in a sequence make for a monotonous and over-obvious effect. As a rule, three may be considered a safe limit." "Appearances" counts the model, so three statements is the limit.
  - The same chapter, p. 15: "Sequence, in which a melodic element recurs on another scale step, is much more frequent than literal repetition in this style, and is an extremely common and important device in contrapuntal music of the tonal period."
  - Ch. "The Two-Part Invention; Motive Development", p. 126, on the motives of the inventions: "There is often some corroboration of segments within the motive. In a the only repetition is a two-note figure of a falling 3rd (not enough to qualify as a sequence). In b the whole first measure is repeated in chracteristic sequential fashion." (The misspelling is the scan's.) Example 1a is a half-measure motive, which among the inventions is No. 1.
- **Aldwell & Schachter, *Harmony and Voice Leading*** (as summarized in a SFCM course supplement, not checked against the book): three iterations is the usual maximum unless the pattern is very short and simple.
- **Horton, Byrne & Ritchey, *Harmony Through Melody*** (secondary, not checked): repetition of a melodic figure should stop at the third statement.
- **Salzer & Schachter, *Counterpoint in Composition*.** Checked on the scan (`~/Documents/_music-study/counterpoint/Salzer-Schachter.pdf`) while planning; three of the story's page numbers were one off and are corrected here.
  - p. 9 (PDF page 26), with Example 1-14: "For similar reasons, the student should avoid the use of so-called sequences. A line such as Example 1-14 is not in keeping with the purposes of species counterpoint." Example 1-14, read from the page (alto clef): C4 F4 E4, D4 G4 F4, E4 A4 F4, D4 G4 E4, F4 E4 D4 C4, with the first two groups of three bracketed and the next two marked by braces.
  - p. 84 (PDF page 101), fourth species: "A series or chain of suspensions forms the closest permissible approximation to the sequence in species counterpoint."
  - p. 353 (PDF page 368), combined species: "Imitation must not be confused with sequence. The latter occurs within a single part; the former, between two different parts. We must still guard against the use of close repetition, sequence, and rhythmical motive within the single line."
  - So a free-counterpoint guide that rewards sequences departs from the species guides on purpose, and the guide's instruction text says so.
- **Bach, two-part inventions**, Bach-Gesellschaft text. No. 1 is in the repository whole (`spec/fixtures/notation/lily_pond/bach_invention_01.ly` and its MusicXML render). Nos. 4, 8, and 10 are the Mutopia Project's LilyPond sources (Allen Garvin, `copyright = "Public Domain"`): `https://raw.githubusercontent.com/MutopiaProject/MutopiaProject/master/ftp/BachJS/BWV775/bach-invention-04/bach-invention-04.ly`, `.../BWV779/bach-invention-08/bach-invention-08.ly`, `.../BWV781/bach-invention-10/bach-invention-10.ly`. The Humdrum encodings (`https://raw.githubusercontent.com/humdrum-tools/inventions/master/kern/inven04.krn` and so on) are Huron's, with derivative formats reserved: for checking in a scratch directory only, never committed.

### Downstream

BardTheory's sequence exercise stores its options beside the key `free_species_with_sequence` and calls `.with` again when it grades. Every option value is a number, a string, or a list of strings, so the options survive a JSON column.

## Implementation Plan

### Approach

A sequence is a voice imitating itself at once, so the finder asks the imitation matcher where each voice's line follows itself, cuts each stretch into statements one model apart, and keeps the runs of statements that move by one step at one distance. Of the readings of a passage it keeps the shortest model, then refuses the trivial ones. A second small pass asks which other voices move with each sequence. `SequentialPassage` scores the best sequence in either voice against its settings, `AvoidOverlongSequences` marks statements from the fourth on, and a new harmony leaf carries both into a registered composite, in the shape `free_species_with_imitation` set.

Build in this order, committing after each step: the value and the finder (steps 1 to 4), the fixtures and repertoire specs (5), the settings and the two guidelines (6 and 7), the guides and registry (8), the strings (9), the registry-wide specs and snapshots (10), CHANGELOG (11).

**Expectations marked (prototype) below were produced by `user-stories/tmp/sequence-prototype/`, which follows this plan's algorithm. A passing spec built on them proves little.** For each Bach expectation, read the bars in the score (the LilyPond fixture for No. 1, the Mutopia text for the others) before writing the spec; the model pitches and statement counts in step 5 were read that way while planning, the positions and match scores were not.

### Step 1. `Sequence::Statement`: one statement

New file `lib/head_music/analysis/sequence/statement.rb`, class `HeadMusic::Analysis::Sequence::Statement`, an immutable value.

`Statement.new(line_notes, model: nil, previous: nil)`. `line_notes` is an array of `HeadMusic::Analysis::ImitationFinder::Line::Note` (each has `voice_event`, `index`, `onset` in subticks, `span`, `pitch`, `position`, `next_position`). `model` and `previous` are Statements, both nil for the model itself.

Each restatement is the model imitated, so it holds two `HeadMusic::Analysis::Imitation`s and reads them:

- `against_model = Imitation.new(model.line_notes.first(length), line_notes)`
- `against_previous = Imitation.new(previous.line_notes.first(length), line_notes)`

`Imitation.new` takes two equal-length arrays of line notes and compares the moves inside them, which is what a statement needs: the move that leads from one statement into the next is not part of either.

| Method | Answers |
| --- | --- |
| `notes` | frozen array of the note events |
| `line_notes` | the line notes it was built from (the finder and `Sequence` read `onset` from them) |
| `length` | notes in the statement |
| `position`, `end_position` | `Content::Position` of the first note; `next_position` of the last |
| `index`, `end_index` | first and last note's index in `voice.notes` |
| `onset` | subticks of the first note |
| `model?` | true for the first statement |
| `complete?`, `cut_short?` | whether it holds as many notes as the model |
| `transposition` | `DiatonicInterval` from the statement before it; nil for the model |
| `transposition_direction` | `:ascending` or `:descending`; nil for the model |
| `interval_match`, `duration_match` | Float: the share of the model's moves whose steps, and whose spans, the statement keeps. 1.0 for the model. A cut-short statement counts the moves it lacks as not kept: `against_model.interval_match * (length - 1) / (model.length - 1)` |
| `match` | `(interval_match + duration_match) / 2` |
| `exact_match` | Float: `against_model.exact_match`, over the moves present; 1.0 for the model |
| `exact?` | `against_model.real?`; true for the model |

### Step 2. `Sequence`: the result

New file `lib/head_music/analysis/sequence.rb`, class `HeadMusic::Analysis::Sequence`, an immutable value built from an array of Statements (the model first) and its companions. New file `lib/head_music/analysis/sequence/companion.rb`: `Sequence::Companion = Data.define(:voice, :statements)`, a voice that moves with the sequence and the statements of the sequence it moves under (at least two).

`Sequence.new(statements, companions: [])`, and `with_companions(companions)` returning a copy, so the finder can build sequences first and attach companions second.

| Method | Answers |
| --- | --- |
| `voice` | the `Content::Voice` |
| `statements` | frozen array; the model first; the last may be cut short |
| `model`, `restatements` | `statements.first`, `statements.drop(1)` |
| `statement_count` | `statements.length` |
| `notes` | every statement's note events |
| `position`, `end_position` | the model's position; the last statement's end |
| `index`, `end_index` | first and last note's index in `voice.notes` |
| `model_length` | notes in the model |
| `offset` | Rational, in whole notes: the second statement's onset less the model's, over `HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_WHOLE` |
| `offset_in_bars` | Rational: `offset` over the length of the model's bar, `meter.counts_per_bar * meter.count_unit.fraction` for `position.meter` (as `Imitation#delay_in_bars`) |
| `step` | `DiatonicInterval`: the first restatement's `transposition` |
| `step_direction` | `:ascending` or `:descending` |
| `steps` | Integer: signed diatonic steps from one statement to the next (-1 is down a second) |
| `interval_match`, `duration_match`, `match`, `exact_match` | the mean of the restatements' |
| `real?` | every restatement `exact?` |
| `kind` | `:real` or `:free` |
| `in_key?` | every note's `pitch.spelling` is in `voice.flow.key_signature.spellings` |
| `cut_short?` | the last statement is |
| `companions` | frozen array of `Companion` |
| `voices` | `[voice, *companions.map(&:voice)]` |
| `contrapuntal?`, `melodic?` | whether it has companions |
| `to_s` | one line: positions, model length, statements, offset, step, kind, match |

A sequence also answers to an imitation's names, since it is a voice imitating itself and `ImitationSettings#fit` reads them: `delay` and `delay_in_bars` (aliases of `offset` and `offset_in_bars`), `transposition` and `transposition_direction` (aliases of `step` and `step_direction`), and `unchanged?` (always true). Say so in one line of the class comment.

`imitation.rb` reached flog 189 before it was split. Keep `Statement` and `Companion` in their own files from the start, and check `bundle exec flog lib/head_music/analysis/sequence*.rb lib/head_music/analysis/sequence_finder` stays well under 200 a file.

### Step 3. `SequenceFinder::Reading`: a self-imitation cut into statements

New file `lib/head_music/analysis/sequence_finder/reading.rb`, class `HeadMusic::Analysis::SequenceFinder::Reading`. It takes one self-imitation and the voice's `Line`, and answers the bare `Sequence`s in it (no companions).

`Reading.new(line, imitation).sequences`:

1. **Slices.** `lag = imitation.lag` is the model's length in notes. Take `line.notes[imitation.leader_index, lag + imitation.length]`, the whole stretch the imitation covers, and cut it with `each_slice(lag)`. Every slice but the last is `lag` notes; the last may be shorter.
2. **Level.** The level between two slices `a` and `b` is the signed diatonic steps `a[j].pitch.steps_to(b[j].pitch)`, where `j` is the index of the first move the two share (`Line.moves(a)[j]` and `Line.moves(b)[j]` agree in `steps` and `span`), or 0 when they share none. Reading the level there and not at the first note keeps a statement with a changed head at its true level, as `Imitation#transposition` does.
3. **Chains.** Walk the slices in order, keeping a current chain that starts with the first slice. A slice joins the chain when all of these hold; otherwise the chain is closed and the slice starts the next one:
   - every slice already in the chain is whole (`lag` notes), so only a chain's last statement can be cut short;
   - the slice is whole, or it has at least two notes and at least half the model (`2 * slice.length >= lag`);
   - the chain holds one slice so far; or the level from the chain's last slice to this one equals the level between the chain's last two, and the onsets are evenly spaced (`slice.first.onset - chain[-1].first.onset == chain[-1].first.onset - chain[-2].first.onset`).
4. **Enough.** Keep a chain when at least two of its slices are whole: a model and one whole restatement.
5. Build each kept chain as a `Sequence`: `Statement.new(slice, model: first, previous: the one before)`.

A changed step therefore ends one sequence, and the statement that changed it begins the next chain, which becomes a sequence only if a whole statement follows it at its own step.

### Step 4. `SequenceFinder`: over a flow

New file `lib/head_music/analysis/sequence_finder.rb`, class `HeadMusic::Analysis::SequenceFinder`.

```ruby
MINIMUM_MODEL_NOTES = 3
SMALLEST_MODEL = 2

def initialize(flow, minimum_model_notes: MINIMUM_MODEL_NOTES)
def sequences        # every voice's, by position and then by the voice's place in flow.voices
def in(voice)        # that voice's sequences, by position
def candidates(voice) # every reading that moves to a new pitch level, before the model is chosen
```

`initialize` raises `ArgumentError` unless `minimum_model_notes` is an Integer of at least 2. The constant's comment gives the two sources (decision 2) and points at `sequence_finder_corpus_spec.rb`.

For each voice of the flow with at least two notes:

1. **The line.** `HeadMusic::Analysis::ImitationFinder::Line.new(voice, meter_scale)`, with `meter_scale = HeadMusic::Time::MeterScale.new(flow.conductor.meter_map)` built once. Memoize one line per voice (`{}.compare_by_identity`); step 4.6 reads the other voices' lines too.
2. **Self-imitations.** `HeadMusic::Analysis::ImitationFinder::Matcher.new(line, line, minimum_notes: HeadMusic::Analysis::ImitationFinder::SMALLEST_MINIMUM, transformations: [:none], duration_scales: [1]).imitations`. Unchanged only: an inverted or augmented restatement is not a sequence. Three notes is the least the matcher accepts, and it is what a three-note model stated twice needs (two agreeing moves). The matcher already refuses a stretch whose agreeing moves are all one interval in one note value, so a scale is never returned; and it bridges a changed note inside a statement, which is how a free sequence stays one stretch.
3. **Candidates.** Every `Reading#sequences` of every self-imitation, less those whose `steps % 7` is zero (the unison and the octave: repetition). These are refused before the model is chosen, so a passage repeated an octave lower cannot hide a sequence inside it.
4. **The model.** Sort the candidates by their number of whole statements, most first; then by the notes in those statements, most first (`whole statements * model_length`); then by `model_length`, shortest first; then by `index`. Take them in that order, keeping one unless more than half of its notes (`index..end_index`) lie inside a single sequence already kept. This is the model-length rule of decision 1. The same sequence read at double its model has half the statements, so the shorter model is taken first and the longer reading falls inside it. A two-statement re-reading shifted against the bar falls inside the sequence it re-reads. A figure and its restatement inside a longer model tie with the longer reading on statements and lose on notes. Notes-first was tried and is wrong: it prefers a loose two-statement reading of eight notes to an exact three-statement one of four (the change-of-step example in the specs).
5. **Size and variety, after the choice.** Keep a chosen sequence when its model holds at least `minimum_model_notes` notes and at least two different pitches. Tested after step 4 on purpose: broken thirds are chosen at their two-note model and refused, where testing first would let the four-note reading through.
6. **Companions.** For each kept sequence and each other voice of the flow, read the other voice's line under the sequence's whole statements. Let `period` be the subticks between statement onsets, and `window(k)` the other line's notes with `statements[k].onset <= onset < statements[k].onset + period`. The voice moves with the sequence from statement `k` to `k + 1` when `window(k)` is not empty and every note in it has a note in `window(k + 1)` exactly `period` later whose pitch lies `sequence.steps` diatonic steps from it (`note.pitch.steps_to(later.pitch) == sequence.steps`). The later window may hold more notes. Take the longest run of consecutive `k` (the earliest on a tie); a run of `n` gives a `Companion` with `n + 1` statements. A voice that holds one note under the whole sequence has empty windows and is no companion. Put this in its own class, `lib/head_music/analysis/sequence_finder/accompaniment.rb` (`Accompaniment.new(sequence, line).companion`), and attach with `Sequence#with_companions`.

`lib/head_music.rb`: after `require "head_music/analysis/imitation_finder/matcher"` add, in this order, `head_music/analysis/sequence`, `head_music/analysis/sequence/statement`, `head_music/analysis/sequence/companion`, `head_music/analysis/sequence_finder`, `head_music/analysis/sequence_finder/reading`, `head_music/analysis/sequence_finder/accompaniment`.

Cost (prototype): every sequence of both voices of Invention 1, whole, in 0.05 s of CPU time.

### Step 5. Fixtures and the repertoire specs

**Fixtures.** No. 1 (`spec/fixtures/notation/music_xml/bach_invention_01.head_music.musicxml`) and No. 8 (`spec/fixtures/notation/kern/bach_invention_08_opening.krn`, bars 1 to 9) hold their sequences already. Nos. 4 and 10 stop short of theirs and are extended in place, keeping the file names:

- `spec/fixtures/notation/kern/bach_invention_04_opening.krn`: bars 1 to 17 (was 1 to 8)
- `spec/fixtures/notation/kern/bach_invention_10_opening.krn`: bars 1 to 8 (was 1 to 5)

Follow the route the imitation story recorded: the Mutopia text (public domain) into ABC, the gem's ABC reader, the gem's kern writer. The ABC below is that transcription, made while planning with a small relative-pitch converter and checked in scratch, note for note (position, pitch, duration), against the Humdrum encodings: equal in both voices of both pieces. Check it again against the Mutopia text bar by bar before using it; do not copy from Humdrum, and do not commit a Humdrum file.

```text
X:1
T:Invention 4, BWV 775, bars 1-17
C:Johann Sebastian Bach
M:3/8
L:1/16
K:Dm
V:upper clef=treble
D E F G A B|^C B A G F E|F2 A2 d2|G2 ^c2 e2|d e f g a b|^c b a g f e|f d e f g a|B a g f e d|e c d e f g|A g f e d c|d e f d e f|G2 z2 z2|c d e c d e|F2 z2 B2-|B2 A2 G2|c B A G F E|F G G3 F|]
V:lower clef=bass
z6|z6|D, E, F, G, A, B,|^C, B, A, G, F, E,|F,2 A,2 D2|E,2 G,2 ^C2|D,2 D2 F,2|G,2 A,2 B,2|C,2 C2 E,2|F,2 G,2 A,2|B, G, A, B, C D|E, D C B, A, G,|A, F, G, A, B, C|D, C B, A, G, F,|E, C, D, E, F, G,|A,, G, F, E, D, C,|D, B,, C,2 C,,2|]
```

```text
X:1
T:Invention 10, BWV 781, bars 1-8
C:Johann Sebastian Bach
M:9/8
L:1/16
K:G
V:upper clef=treble
G2 B2 d2 B2 G2 d2 B2 G2 g2|f4 d2 a2 f2 d2 a2 f2 d2|g2 d2 B2 =f2 d2 B2 f2 d2 B2|e2 c2 A2 F2 A2 c2 e2 d2 c2|d2 B2 G2 E2 G2 B2 d2 c2 B2|c2 A2 F2 D2 F2 A2 c2 B2 A2|B2 c2 d2 e2 B2 g2 e2 B2 g2|A2 B2 ^c2 d2 A2 f2 d2 A2 f2|]
V:lower clef=bass
z12 z6|D,2 F,2 A,2 F,2 D,2 A,2 F,2 D,2 C2|B,4 G,2 D2 B,2 G,2 D2 B,2 G,2|C2 E2 C2 A,2 C2 A,2 F,2 G,2 A,2|B,2 D2 B,2 G,2 B,2 G,2 E,2 F,2 G,2|A,2 C2 A,2 F,2 A,2 F,2 D,2 E,2 F,2|G,6- G,2 F,2 E,2 D,2 E,2 ^C,2|F,6- F,2 E,2 D,2 ^C,2 D,2 B,,2|]
```

Write each with `File.write(path, HeadMusic::Notation::ABC.parse(abc).to_kern)`, ending in a newline. The ornaments are left out, as before. The new note counts are 81 and 70 for No. 4 and 71 and 56 for No. 10 (prototype).

Extending the fixtures touches the imitation story's specs. In `spec/head_music/analysis/imitation_finder_inventions_spec.rb` change `note_counts` to `[81, 70]` and `[71, 56]` and the bar ranges in the header comment; every other expectation there holds (prototype: the first two imitations of No. 4, the first of No. 10, and the `ImitativeOpening` fitness of both, 1.0 and 0.9706, are the same on the longer files). Run `spec/head_music/analysis` and `spec/head_music/style/guidelines/imitative_opening_spec.rb` after the change. Then `MUSESCORE_FIXTURES=1 bundle exec rake oracles`, so the specs that sweep the kern directory actually read the new files.

**New spec `spec/head_music/analysis/sequence_finder_inventions_spec.rb`**, with a header comment giving each fixture's source as the imitation spec does. Pick the voices by entry order (`flow.voices.min_by { |voice| voice.notes.first.position }` is the upper voice in all four).

The sequences to assert. Statement counts, steps, and model pitches were read in the scores; positions, offsets, and match scores are (prototype).

| Invention | Voice | From, to | Model | Model notes | `offset`, in bars | Step | Statements | `in_key?` | Moves with it |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1, C major, 4/4 | upper | 3:1:240, 5:1:480 | A5 G5 F5 E5 G5 F5 A5 G5 | 8 | 1/2, 1/2 | major third, descending | 4, at 3:1:240, 3:3:240, 4:1:240, 4:3:240 | false (F♯4 in the fourth) | lower, statements 1 to 3 |
| 1 | lower | 3:1:480, 4:3:480 | B3 C4 D4 E4 | 4 | 1/2, 1/2 | major third, descending | 3 | false (F♯3) | upper, 1 to 3 |
| 1 | lower | 9:1:240, 11:3:240 | G4 F4 E4 D4 F4 E4 G4 F4 E4 F4 D4 E4 | 12 | 1, 1 | major second, ascending | 3, the third cut short: 8 of 12 notes, from 11:1:240 | false (B♭4 in the third) | upper, 1 to 2 |
| 1 | lower | 11:1:240, 13:1:480 | B♭4 A4 G4 F4 A4 G4 B♭4 A4 | 8 | 1/2, 1/2 | minor third, descending | 4 | false | upper, 1 to 3 |
| 1 | upper | 11:1:480, 12:3:480 | C♯5 D5 E5 F5 | 4 | 1/2, 1/2 | major third, descending | 3 | false | lower, 1 to 3 |
| 4, D minor, 3/8 | upper | 5:1:240, 11:1:240 | E5 F5 G5 A5 B♭5 C♯5 B♭5 A5 G5 F5 E5 F5 | 12 | 3/4, 2 | major second, descending | 3, at 5:1:240, 7:1:240, 9:1:240 | false (C♯5) | none |
| 4 | upper | 11:1:000, 14:2:000 | D5 E5 F5 D5 E5 F5 G4 | 7 | 3/4, 2 | major second, descending | 2 | true | lower, 1 to 2 |
| 4 | lower | 11:1:000, 15:1:000 | B♭3 G3 A3 B♭3 C4 D4 E3 D4 C4 B♭3 A3 G3 | 12 | 3/4, 2 | minor second, descending | 2 | true | upper, 1 to 2 |
| 8, F major, 3/4 | upper | 4:1:000, 7:1:000 | A5 C6 B♭5 C6, three times | 12 | 3/4, 1 | major third, descending | 3, bars 4, 5, 6 | true | lower, 2 to 3 |
| 8 | lower | 5:1:000, 8:1:000 | A4 C5 B♭4 C5, three times | 12 | 3/4, 1 | major third, descending | 3, bars 5, 6, 7 | true | upper, 1 to 2 |
| 10, G major, 9/8 | upper | 4:1:000, 7:1:000 | E5 C5 A4 F♯4 A4 C5 E5 D5 C5 | 9 | 9/8, 1 | major second, descending | 3, bars 4, 5, 6 | true | lower, 1 to 3 |
| 10 | lower | 4:1:000, 7:1:000 | C4 E4 C4 A3 C4 A3 F♯3 G3 A3 | 9 | 9/8, 1 | minor second, descending | 3 | true | upper, 1 to 3 |

Every one of these is `kind` `:free` with `match` 1.0, except the cut-short one, whose statement matches are 1.0, 1.0, and 7/11 (prototype).

What each row shows, for the example names:

- No. 1, bars 3 to 4: the inverted motive four times, each a third lower, over eighths that fall the same way. The model begins on the second sixteenth of the bar, not on the beat. Four statements: Bach passes Kennan's limit, which is "a safe limit" and "as a rule".
- No. 1, bars 9 to 11, lower: a third statement that breaks off after eight notes, where the next sequence (bars 11 to 12) begins on the same note. Both are reported.
- No. 4, bars 5 to 10: the model is two bars long and starts on the second sixteenth of bar 5, because bar 5's first note (D5) is the motive's own and bar 7's (F5) is not its transposition. The step is a second although the statements span two bars each.
- No. 4, bars 11 to 16, lower: bars 15 to 16 restate the pattern a fourth lower, not a second. The sequence is bars 11 to 14; pin `statement_count` 2 and `end_position` 15:1:000.
- No. 8, bars 4 to 6: the model is the bar, twelve notes, not the beat. The four-note figure repeats three times at one pitch inside each bar, which is repetition, and moves only at the barline. This is the repertoire example of the model-length rule.
- No. 8: a canon, so the lower voice is one bar behind and moves with the upper voice's second and third statements only.
- No. 10, bars 4 to 6: both voices in sequence over the same three bars.

Also assert, loosely: `SequenceFinder.new(flow).sequences` on the whole of No. 1 is not empty and every sequence in it has at least two statements, a model of at least three notes, and a step that is neither a unison nor an octave. The prototype found 11 on No. 1; do not pin the number.

### Step 6. `Guideline::SequenceSettings`

New file `lib/head_music/style/guideline/sequence_settings.rb`, class `HeadMusic::Style::Guideline::SequenceSettings`. It holds a `HeadMusic::Style::Guideline::ImitationSettings` for the three settings the two guidelines share and adds two of its own (delegation, not a subclass).

```ruby
DEFAULT_STATEMENTS = 3
DIRECTIONS = %i[ascending descending].freeze

def initialize(statements: DEFAULT_STATEMENTS, direction: nil, offset: nil, kind: nil, transposition: nil)
def to_h    # {statements:, offset:, kind:, transposition:, direction:}
def fit(sequence)             # statements_fit * direction_fit * shared.fit(sequence)
def statements_fit(sequence)  # public: the guideline reads it to choose its sentence
```

- `statements`: an Integer of at least 2, else `ArgumentError` ("statements: must be an Integer of at least 2").
- `direction`: nil, or one of `DIRECTIONS` (a String is converted), else `ArgumentError` naming the two.
- `offset`, `kind`, `transposition`: passed to `ImitationSettings.new`, which validates them and raises by name. `transposition: nil` (any) is this guideline's default; an interval or list is compared by simple number.
- `statements_fit`: `[sequence.statements.sum(&:match) / statements, 1].min`. The model's match is 1.0, so two exact statements where three are asked score 2/3, three with the last cut to two notes of four score `(1 + 1 + 1/3) / 3`, and four loose ones can still reach 1.
- `direction_fit`: 1 when unset or equal to `sequence.step_direction`, else `HeadMusic::PENALTY_FACTOR`. There is no "how far" for a wrong direction.
- `shared.fit(sequence)` is `ImitationSettings#fit`, which reads `delay_in_bars`, `delay`, `exact_match`, `unchanged?`, `kind`, and `transposition.simple_number`: the names step 2 gives `Sequence`. So `offset: 1` on half-bar statements scores 0.5; `kind: :real` scores `exact_match`; `kind: :free` on a real sequence scores one penalty factor; a third where a second was asked scores one penalty factor per step away.

`lib/head_music.rb`: require `head_music/style/guideline/sequence_settings` after `head_music/style/guideline/imitation_settings`.

### Step 7. The guidelines

**`lib/head_music/style/guidelines/sequential_passage.rb`**, class `HeadMusic::Style::Guidelines::SequentialPassage < HeadMusic::Style::Guideline`. Model it on `imitative_opening.rb`: an eager `.with` that normalizes through the settings, a class `settings` method the instance also calls (the spec helper `assess(guideline, voice, **config)` builds a `GuideItem` without `.with`), `self.template_values(_config) = {}`, `self.violation_keys` listing all three, and an instance `violation_key`.

```ruby
SETTING_NAMES = %i[statements offset kind transposition direction].freeze
VIOLATIONS = %w[default short missed_setting].freeze

def self.with(statements: SequenceSettings::DEFAULT_STATEMENTS, offset: nil, kind: nil, transposition: nil, direction: nil, **options)
```

- The sequences read: `HeadMusic::Analysis::SequenceFinder.new(flow)`, `finder.in(voice)` plus `finder.in(companion)` when there is a companion (`cantus_firmus`, the first other voice, as `ImitativeOpening` has it). A voice alone is graded on its own sequences, so the guideline also serves a melody.
- The sequence graded is the one with the highest `settings.fit(sequence)`. With none, the score is 0.
- `marks`: `[]` when the voice has no notes or the score is 1. Otherwise one `HeadMusic::Style::Mark.for_all(marked_notes, fitness: score)`. `marked_notes`: the sequence's `notes` when it is in the graded voice; when it is in the companion, the graded voice's notes that begin within the sequence (`position >= sequence.position && position < sequence.end_position`), or all its notes if none do; all the voice's notes when no sequence was found.
- `violation_key`: `default` when no sequence was found; `short` when `settings.statements_fit(sequence) < 1`; else `missed_setting`.
- Both voices get the same score, because the sequences read are the same whichever voice is graded.
- The class comment says what is graded, that either voice may carry the sequence, and that the species guides have the student avoid sequences (Salzer and Schachter, pp. 9 and 353), so this rule belongs to free counterpoint only.

**`lib/head_music/style/guidelines/avoid_overlong_sequences.rb`**, class `HeadMusic::Style::Guidelines::AvoidOverlongSequences < HeadMusic::Style::Guideline`. No configuration.

```ruby
LIMIT = 3

def marks
  HeadMusic::Analysis::SequenceFinder.new(flow).in(voice).flat_map do |sequence|
    sequence.statements.drop(LIMIT).map { |statement| HeadMusic::Style::Mark.for_all(statement.notes) }
  end
end
```

One mark at the default fitness for each statement past the third, so a fourth statement costs one penalty factor and a fifth two: the grade falls with each further statement and nothing ends it. A cut-short fourth statement is a statement and is marked. Only the graded voice's own sequences count; the other voice's are its own business. The comment above `LIMIT` quotes Kennan p. 16 ("too many consecutive appearances of a pattern in a sequence make for a monotonous and over-obvious effect. As a rule, three may be considered a safe limit.") and says that "appearances" counts the model.

`lib/head_music.rb`: require `head_music/style/guidelines/avoid_overlong_sequences` after `avoid_overlapping_voices` and `head_music/style/guidelines/sequential_passage` after `second_species_break`, in the alphabetical list. Both need only `Guideline`, the settings, and the analysis files, which load earlier.

### Step 8. The guides and the registry

- New file `lib/head_music/style/guides/free_species_with_sequence_harmony.rb`:

  ```ruby
  class HeadMusic::Style::Guides::FreeSpeciesWithSequenceHarmony < HeadMusic::Style::Guides::FreeSpeciesHarmony
    def self.items_by_tier(
      bars: nil, statements: HeadMusic::Style::Guideline::SequenceSettings::DEFAULT_STATEMENTS,
      offset: nil, kind: nil, transposition: nil, direction: nil
    )
      inherited = super(bars: bars)
      normalize(
        gate: inherited[:gate],
        primary: [
          *inherited[:primary],
          HeadMusic::Style::Guidelines::SequentialPassage.with(
            statements: statements, offset: offset, kind: kind, transposition: transposition, direction: direction
          )
        ],
        secondary: [*inherited[:secondary], HeadMusic::Style::Guidelines::AvoidOverlongSequences]
      )
    end
  end
  ```

  The keyword signature is what `CompositeGuide#with` reads to route the five settings and `bars:` here and `dotted_rhythms:` to the melody guide. A class comment says what the guide adds, why it is a leaf (a composite holds guides, not items), and that it rewards what the species guides forbid, with the Salzer and Schachter pages.
- `lib/head_music/style/guide.rb`: add `HeadMusic::Style::Guides::FreeSpeciesWithSequenceHarmony` to `GUIDE_CLASSES` after `FreeSpeciesWithImitationHarmony`, and `"free_species_with_sequence" => %w[free_species_melody free_species_with_sequence_harmony]` to `COMPOSITE_MEMBERS`.
- `lib/head_music.rb`: require `head_music/style/guides/free_species_with_sequence_harmony` after `free_species_with_imitation_harmony`, before `head_music/style/guide`.

### Step 9. Strings

Use the Edit tool on the YAML files (or a script written with the Write tool that asserts no value holds a backslash or a double quote, as the translations story did). French takes a literal no-break space (U+00A0) before a colon or semicolon, as the existing `fr.yml` entries do. No en_GB entry: none of these sentences names a note value or a neighbor tone.

`lib/head_music/locales/en.yml`, under `head_music.style.guidelines`:

```yaml
sequential_passage:
  name: "Sequence"
  instruction: "Include a sequence: state a pattern of three or more notes, then restate it at once, each time a step or more higher or lower."
  violations:
    default: "Include a sequence: no pattern of three or more notes is restated at once at a new pitch level."
    short: "Carry the sequence further: restate the whole pattern as many times as asked."
    missed_setting: "Move the pattern by the interval, in the direction, at the distance, and with the strictness asked for."
avoid_overlong_sequences:
  name: "No overlong sequences"
  instruction: "State the pattern of a sequence no more than three times in a row."
  violations:
    default: "Break off the sequence after its third statement: a pattern heard a fourth time in a row turns mechanical."
```

and under `head_music.style.guides`:

```yaml
free_species_with_sequence:
  instruction: "Compose two voices together in the techniques of the species, and work a sequence into one of them: a pattern restated at once at a new pitch level. The species guides have you avoid sequences; this guide asks for one on purpose. No cantus firmus is given; you write both lines, mixing note values freely and treating every dissonance between them as its figure demands."
free_species_with_sequence_harmony:
  instruction: "Write two lines together with no cantus firmus, working a sequence into one of them (which the species guides have you avoid), explaining every dissonance between them, keeping their textures apart, and closing with the clausula vera."
```

As the imitation guideline's sentences do not state the configured settings, these do not either: a count or an interval inside the sentence would need plural forms and declined interval names in German and Russian. The exercise that sets the options states them.

Proposed translations, unreviewed, in the voice of each file's `free_species_with_imitation` entries. The word for sequence is each language's term of art: `Sequenz`, `marche` (French; `séquence` is the anglicism), `progressione` (Italian), `progresión` (Spanish, Zamacois's word; `secuencia` is also current), `секвенция`.

| Key | de | fr | it | es | ru |
| --- | --- | --- | --- | --- | --- |
| `sequential_passage.name` | Sequenz | marche mélodique | progressione | progresión | секвенция |
| `instruction` | Eine Sequenz einbauen: ein Modell aus mindestens drei Tönen aufstellen und es unmittelbar danach wiederholen, jedes Mal um eine Stufe oder mehr höher oder tiefer. | Introduire une marche : exposer un modèle d'au moins trois notes, puis le reprendre aussitôt, chaque fois un degré ou plus au-dessus ou au-dessous. | Inserire una progressione: esporre un modello di almeno tre note e ripeterlo subito, ogni volta un grado o più sopra o sotto. | Incluir una progresión: exponer un modelo de al menos tres notas y repetirlo enseguida, cada vez un grado o más por encima o por debajo. | Вводить секвенцию: излагать мотив не менее чем из трёх нот и сразу повторять его, каждый раз на ступень или более выше или ниже. |
| `violations.default` | Eine Sequenz einbauen: Kein Modell aus mindestens drei Tönen wird unmittelbar auf einer anderen Stufe wiederholt. | Introduire une marche : aucun modèle d'au moins trois notes n'est repris aussitôt sur un autre degré. | Inserire una progressione: nessun modello di almeno tre note viene ripetuto subito su un altro grado. | Incluir una progresión: ningún modelo de al menos tres notas se repite enseguida en otro grado. | Вводить секвенцию: ни один мотив не менее чем из трёх нот не повторяется сразу на другой ступени. |
| `violations.short` | Die Sequenz weiterführen: das ganze Modell so oft wiederholen wie verlangt. | Poursuivre la marche : reprendre le modèle entier autant de fois que demandé. | Proseguire la progressione: ripetere l'intero modello tante volte quante sono richieste. | Continuar la progresión: repetir el modelo entero tantas veces como se pide. | Продолжать секвенцию: повторять весь мотив столько раз, сколько задано. |
| `violations.missed_setting` | Das Modell im verlangten Intervall, in der verlangten Richtung, im verlangten Abstand und so streng wie verlangt versetzen. | Déplacer le modèle de l'intervalle, dans le sens, à la distance et avec la rigueur demandés. | Spostare il modello dell'intervallo, nella direzione, alla distanza e con il rigore richiesti. | Desplazar el modelo al intervalo, en la dirección, a la distancia y con el rigor que se piden. | Перемещать мотив на заданный интервал, в заданном направлении, на заданном расстоянии и с заданной строгостью. |

The two guide instructions:

- **de.** `free_species_with_sequence`: „Zwei Stimmen gemeinsam in den Techniken der Gattungen komponieren und in eine von ihnen eine Sequenz einbauen: ein Modell, das unmittelbar auf einer anderen Stufe wiederholt wird. Die Leitfäden der Gattungen lassen Sequenzen vermeiden; dieser verlangt bewusst eine. Ein Cantus firmus ist nicht gegeben; beide Stimmen sind selbst zu schreiben, die Notenwerte frei zu mischen und jede Dissonanz zwischen den Stimmen so zu behandeln, wie ihre Figur es verlangt.“ `free_species_with_sequence_harmony`: „Zwei Stimmen ohne Cantus firmus gemeinsam schreiben, in eine von ihnen eine Sequenz einbauen (die in den Gattungen zu vermeiden ist), jede Dissonanz zwischen ihnen begründen, ihre Satzweisen auseinanderhalten und mit der Clausula vera schließen.“
- **fr.** « Composer deux voix ensemble selon les techniques des espèces et introduire une marche dans l'une d'elles : un modèle repris aussitôt sur un autre degré. Les guides des espèces font éviter les marches ; celui-ci en demande une à dessein. Aucun cantus firmus n'est donné ; il s'agit d'écrire les deux lignes, en mêlant librement les valeurs de notes et en traitant chaque dissonance entre elles comme sa figure l'exige. » and « Écrire deux lignes ensemble sans cantus firmus, en introduisant une marche dans l'une d'elles (ce que les espèces font éviter), en justifiant chaque dissonance entre elles, en gardant leurs textures distinctes et en concluant par la clausula vera. »
- **it.** «Comporre due voci insieme con le tecniche delle specie e inserire in una di esse una progressione: un modello ripetuto subito su un altro grado. Le guide delle specie fanno evitare le progressioni; questa ne richiede una di proposito. Non è dato alcun cantus firmus; vanno scritte entrambe le linee, mescolando liberamente i valori di nota e trattando ogni dissonanza tra di esse come richiede la sua figura.» and «Scrivere due linee insieme senza cantus firmus, inserendo in una di esse una progressione (che le specie fanno evitare), giustificando ogni dissonanza tra di esse, tenendo distinte le loro scritture e chiudendo con la clausula vera.»
- **es.** «Componer dos voces a la vez con las técnicas de las especies e incluir en una de ellas una progresión: un modelo repetido enseguida en otro grado. Las guías de las especies hacen evitar las progresiones; esta pide una a propósito. No se da ningún cantus firmus; hay que escribir las dos líneas, mezclando libremente los valores de nota y tratando cada disonancia entre ellas como exige su figura.» and «Escribir dos líneas a la vez sin cantus firmus, incluyendo en una de ellas una progresión (que las especies hacen evitar), justificando cada disonancia entre ellas, manteniendo distintas sus texturas y concluyendo con la clausula vera.»
- **ru.** «Сочинять два голоса вместе в технике разрядов и вводить в один из них секвенцию: мотив, который сразу повторяется на другой ступени. Руководства по разрядам учат избегать секвенций; это требует её намеренно. Cantus firmus не задан; нужно писать обе линии, свободно смешивая длительности и трактуя каждый диссонанс между линиями так, как требует его фигура.» and «Писать две линии вместе без cantus firmus, вводя в одну из них секвенцию (которой разряды учат избегать), объясняя каждый диссонанс между ними, различая их фактуры и заканчивая оборотом clausula vera.»

The quotation marks above are this document's; the YAML values carry none.

### Step 10. Registry-wide specs and snapshots

Registering two guides and two items moves pinned numbers. Change each deliberately:

- `spec/head_music/style/guide_spec.rb`: `all.length` and `keys.uniq.length` go from 35 to 37; add `free_species_with_sequence` and `free_species_with_sequence_harmony` to `published_keys`.
- `spec/head_music/style/guide_strings_spec.rb`: `guides.size` 35 to 37 and `items.size` 79 to 81; add `free_species_with_sequence_harmony` to `TAUGHT_LEAF_GUIDES` and `free_species_with_sequence` to the composites in `TAUGHT_GUIDES`; the canary `taught_template_keys.size` goes from 49 to 56 (five `sequential_passage` keys and two guide instructions; `avoid_overlong_sequences` is secondary and not among them). Run it before adding the translations and confirm it fails on exactly those seven keys in each of the five locales. Update the comment that counts German's style leaves.
- `spec/head_music/style/guides/base_spec.rb`: `harmonic_guides.length` 9 to 10; add a `"free_species_with_sequence_harmony"` entry to the rules-held list: `free_species_harmony`'s list plus `AvoidOverlongSequences` and `SequentialPassage`.
- `spec/head_music/style/guides/composite_guide_spec.rb`: add the new composite to `expected_members`; add examples, beside the imitation ones, that `Guide.get!("free_species_with_sequence").with(statements: 4, offset: 1, kind: :real, transposition: :major_second, direction: :descending, bars: 8..12, dotted_rhythms: true)` routes each option to the member that takes it (the item's config is `{statements: 4, offset: 1, kind: :real, transposition: [2], direction: :descending}`), keeps the registered display name ("Free Species With Sequence") and instruction, has a nil `key`, that an unknown option raises, and that a setting the guideline cannot read raises by name (`statements: 1`, `direction: :sideways`).
- `spec/head_music/style/guide_species_diagonal_spec.rb`: add `free_species_with_sequence` to the composites with no diagonal and to the comment.
- `spec/head_music/style/guide_item_strings_spec.rb`: add `["AvoidOverlongSequences", {}, "<its violation>"]` and `["SequentialPassage", {statements: 3, offset: nil, kind: nil, transposition: nil, direction: nil}, "<the default violation>"]` to `GUIDE_ITEM_STRINGS`, in alphabetical place, then regenerate `spec/fixtures/style/english_strings.yml` with `bundle exec rake style:snapshot_english` and read the diff: only additions.
- `spec/fixtures/style/corpus_fitness.json`: copy it aside first (copy, never `git stash`), regenerate with `bundle exec rake style:snapshot_corpus_fitness`, and diff. Expect 392 added rows (196 corpus entries for each of the two new guides; the file holds 6860 today) and no changed row. A changed existing row stops the work. Read some of the new rows as melodies: all but one of the species exercises hold no three-statement sequence (the corpus spec), so wherever the gates pass, its `free_species_with_sequence_harmony` grade should sit below its `free_species_harmony` grade, by more where it holds no sequence at all and by less where it holds two statements.

### Step 11. CHANGELOG

Under `## [Unreleased]`, `### Added`, written from the final diff: `Analysis::SequenceFinder` and `Analysis::Sequence` (what is found; the three-note minimum and its sources; that unison and octave restatement, scales, and two-note figures are not sequences; the shortest-model rule; what a companion is); `Style::Guidelines::SequentialPassage` and its five settings; `Style::Guidelines::AvoidOverlongSequences` and Kennan's limit; the guides `free_species_with_sequence` and `free_species_with_sequence_harmony`; the two kern fixtures extended; the corpus snapshot gaining its rows with none changed; the translations. Nothing here is breaking against v24.0.0.

### Data model changes

None. No content class changes; the new classes read flows.

### Tests

Build flows with `HeadMusic::Notation::ABC.parse`, `L:1/4` in 4/4 unless noted, with `V:upper` and `V:lower` where a second voice matters. Every result below is (prototype) unless it says arithmetic.

`spec/head_music/analysis/sequence_finder_spec.rb`:

- three statements: `c d e f|d e f g|e f g a|b2 c'2|]`. One sequence: model C5 D5 E5 F5, `statement_count` 3, `offset` 1, `offset_in_bars` 1, step a major second ascending, `steps` 1, `match` 1.0, `kind` `:free`, `in_key?`, `melodic?`
- the model-length rule: `c e d c|d f e d|e g f e|f a g f|g b a g|a c' b a|g4|]` is six statements of four notes, not three of eight; and `c d e f|d e f g|e f g a|f g a b|c'4|]` is four of four
- a model that is itself a figure and its restatement: `c e d c e g f e|d f e d f a g f|c8|]` (`L:1/8`) is one sequence of two eight-note statements, a second up; the inner pair is not reported
- two statements suffice when the model varies: `c e d c|d f e d|g2 e2|c4|]`. Two statements of a scale fragment do not: `c d e f|d e f g|c'2 g2|c4|]` gives nothing, the matcher's variety rule
- not sequences, each giving nothing: a scale (`L:1/8`, `c d e f g a b c'|d' e' f' g' a' g' f' e'|]`); broken thirds (`L:1/8`, `c e d f e g f a|g b a c' b d' c'2|]`); a trill (`L:1/8`, `c d c d c d c d|e8|]`); an Alberti figure over one harmony and then another (`L:1/8`, `c g e g c g e g|B g d g B g d g|c8|]`); repeated notes rising (`M:12/8`, `L:1/8`, `c c c d d d e e e f f f|g12|]`); a two-note model (`c2 A2|d2 B2|e2 c2|f4|]`); a bar repeated at the octave (`c e d c|c' e' d' c'|g4|]`) and at the unison
- an Alberti figure in sequence is a sequence: `L:1/8`, `c g e g d a f a|e b g b c2 c2|]`, three statements of four notes, half a bar apart
- an octave repetition does not hide the sequences inside it: `M:10/8`, `L:1/8`, `c e d d f e e g f c|C E D D F E E G F C|]` gives two sequences, one in each bar, three statements of three notes
- Salzer and Schachter's Example 1-14 (p. 9), whole notes: C4 F4 E4 D4 G4 F4 E4 A4 F4 D4 G4 E4 F4 E4 D4 C4. One sequence from the first note: model of three notes, a second up, three statements, the third cut short at two notes with match 0.5. The header comment cites the example as the source for "three notes are a model"
- the minimum: with `minimum_model_notes: 2`, broken thirds are a sequence; `minimum_model_notes: 1` raises
- a third statement cut short for the cadence: `c e d c|d f e d|e g d2|c4|]` has three statements, the third of two notes, statement matches 1.0, 1.0, 1/3; cut after one note (`c e d c|d f e d|e B c2|c4|]`) it has two
- a second statement with a changed ending leaves no sequence: `c e d c|d f e B|c4|]`
- a changed note inside a statement: `L:1/8`, `c e d c B c d e|d f e d c d f f|e g f e d e f g|c'8|]` is one sequence whose second statement matches below 1.0
- restated after other material is not a sequence: `c e d c|g a b g|d f e d|c4|]`
- a change of step ends it: `c e d c|d f e d|e g f e|a c' b a|g4|]` has three statements of four notes; the bar a fourth higher is not a fourth statement, and the passage is not read as two loose statements of eight notes
- rests between statements are read through: `c e d z|d f e z|e g f z|c4|]` is three statements of three notes one bar apart
- real, leaving the key: `c d e c|d e ^f d|e ^f ^g e|c4|]` is `:real`, `exact_match` 1.0, and not `in_key?`
- companions, upper `e g f e|d f e d|c e d c|B4|c4|]` throughout:
  - over a descending bass `C4|B,4|A,4|G,4|C4|]`: contrapuntal, the lower voice moves with statements 1 to 3 (the pattern in tenths over a descending bass)
  - over a bass falling by fifths `A,2 D2|G,2 C2|F,2 B,2|G,4|C4|]`: contrapuntal, statements 1 to 3
  - over a held note `C4-|C4-|C4|G,4|C4|]`: melodic
  - over a free bass `C2 E2|F2 D2|G2 C2|G,4|C4|]`: melodic (check this one against the built finder; the prototype ran a bass that happened to move with two statements)
  - over a bass that moves with two of three, `C4|B,4|F4|G,4|C4|]`: one companion with statements 1 to 2
  - both voices patterned, the bass a beat late, `z C E D|z B, D C|z A, C B,|G,4|C4|]`: each voice's sequence names the other as companion for all three statements
- two plain scales hold no sequence: the 7–6 chain `z2 c2-|c2 B2-|B2 A2-|A2 G2-|G2 ^F2|G4|]` over `E4|D4|C4|B,4|A,4|G,4|]`. The example's comment cites Salzer and Schachter p. 84
- a three-voice flow: sequences are found in each voice, and a sequence can have two companions
- `sequences` is sorted by position; `in(voice)` holds only that voice's; a voice of one note yields nothing
- for each rule (unison and octave, each key of the model choice, size after choice, two pitches, one step, even spacing, whole restatement, half the model), delete it and confirm an example above fails

`spec/head_music/analysis/sequence_spec.rb` and `spec/head_music/analysis/sequence/statement_spec.rb`: the values' arithmetic on one small flow: `offset` against `RhythmicDuration.get("whole").fraction`, `offset_in_bars` in 3/4, `steps` and `step_direction` descending, the aliases, `voices`, `to_s`; a statement's `transposition` (nil for the model; major then minor second in a diatonic sequence), its shares when cut short, `exact?`.

`spec/head_music/analysis/sequence_finder_corpus_spec.rb`, the justification of the minimum. Over the ten example groups the imitation corpus spec uses (44 flows), every voice of at least three notes (88 voices):

- no voice holds a sequence of four or more statements
- one voice holds a sequence of three: the constructed triple-meter third species exercise, excluded by name with what it is (D5 E5 D5 from bar 8, the third statement cut short)
- it would catch a lower minimum: at `minimum_model_notes: 2` more than five sequences have three statements (nine in the prototype)
- a comment records the prototype's counts (17 sequences in 14 voices at three notes, 27 in 24 at two) and that the two-statement ones are why the guideline's default is three

`spec/head_music/analysis/sequence_finder_inventions_spec.rb`: step 5.

`spec/head_music/style/guideline/sequence_settings_spec.rb`: defaults; `to_h`; each validation raising by name (`statements: 1`, `statements: 2.5`, `direction: :sideways`, and the three `ImitationSettings` already refuses); `fit` for each setting, by arithmetic.

`spec/head_music/style/guidelines/sequential_passage_spec.rb`, upper `e g f e|d f e d|c e d c|B4|c4|]` over lower `C2 E2|F2 D2|G2 C2|G,4|C4|]` unless noted. Fitness values are arithmetic from step 6:

- adherent in both voices by default; adherent in both when the sequence is in the lower voice only
- no sequence: both voices marked, fitness 0, the default sentence
- two statements where three are asked: 2/3, the `short` sentence; `statements: 2` makes it adherent; `statements: 4` on three scores 3/4
- the third statement cut to two notes: `(1 + 1 + 1/3) / 3`
- `offset: 1` adherent; `offset: 0.5` scores 0.5; `offset: "whole"` equals `offset: 1` in 4/4
- `transposition: :major_second` and `transposition: 2` adherent; `transposition: 3` scores `PENALTY_FACTOR`; a list accepts any member
- `direction: :descending` adherent; `direction: :ascending` scores `PENALTY_FACTOR`, the `missed_setting` sentence
- `kind: :real` scores the sequence's `exact_match` (below 1 here, since a diatonic sequence changes interval qualities); on the real one above it is adherent, and `kind: :free` on that one scores `PENALTY_FACTOR`
- the best sequence is the one graded: a passage with a two-statement and a three-statement sequence scores 1
- a voice with no companion voice is graded on its own sequences
- `.with` raises for each unreadable setting
- on the fixtures: adherent on Inventions 1, 8, and 10 in both voices; on No. 4 too (the three statements of bars 5 to 10)
- for each factor, delete it and confirm an example fails

`spec/head_music/style/guidelines/avoid_overlong_sequences_spec.rb`, with a header comment quoting Kennan p. 16:

- three statements are adherent
- four statements: one mark over the fourth statement's notes, fitness `PENALTY_FACTOR`; five: two marks, `PENALTY_FACTOR**2`
- the model-length rule decides: the six-bar example above carries three marks, where a two-bar reading would carry none
- a cut-short fourth statement is marked
- the other voice's overlong sequence does not mark this voice
- Invention 1: the upper voice is marked at 4:3:240, the fourth statement of bars 3 to 4. Bach passes the limit; the guideline discounts and nothing more

`spec/head_music/style/guides/free_species_with_sequence_harmony_spec.rb`, after the imitation leaf's spec: membership by tier (primary is free species harmony's plus `SequentialPassage`; secondary is its plus `AvoidOverlongSequences`; `BarCount` only with `bars:`); the default item config; settings passed through; a setting the guideline cannot read refused; a passage with a sequence grades higher than the same passage with the restatements rewritten, and the difference comes from `SequentialPassage` alone.

Never assert on console output. Targeted commands (`bundle exec rspec` runs serially without coverage):

```bash
bundle exec rspec spec/head_music/analysis/sequence_finder_spec.rb spec/head_music/analysis/sequence_spec.rb spec/head_music/analysis/sequence
bundle exec rspec spec/head_music/analysis/sequence_finder_corpus_spec.rb spec/head_music/analysis/sequence_finder_inventions_spec.rb
bundle exec rspec spec/head_music/analysis spec/head_music/notation/kern
bundle exec rspec spec/head_music/style/guideline/sequence_settings_spec.rb spec/head_music/style/guidelines/sequential_passage_spec.rb spec/head_music/style/guidelines/avoid_overlong_sequences_spec.rb spec/head_music/style/guidelines/imitative_opening_spec.rb
bundle exec rspec spec/head_music/style spec/head_music/analysis spec/head_music/named spec/head_music_spec.rb
bundle exec rubocop -a lib spec
bundle exec rake validate   # judge by exit status
bundle exec rake            # coverage, once at the end
MUSESCORE_FIXTURES=1 bundle exec rake oracles
```

### Risks and open questions

- **The expectations come from a prototype of the same algorithm.** See the note under Approach. The prototype levels a statement at the first move it shares with the one before; if the built `Statement` reads `Imitation#transposition` and a count differs, look at the score first.
- **The matcher's entry extension.** `Matcher::Sweep#entry_move` reaches back up to two moves when the follower enters after a rest in the leader's rhythm. On a line against itself that can add a changed head note to the model and the first restatement. It read correctly in the one case tried (a pickup whose pitch differs between statements becomes a statement's changed first note). Pin one such example, and if a model comes out a note early, start the reading at the first agreeing move.
- **Readings that overlap by half or less are both reported**, as the cut-short third statement and the next sequence are in Invention 1, bars 9 to 12. The guideline takes the best one, so this matters only to a caller listing sequences.
- **A statement belongs to one sequence.** When the step changes, the statement before the change is not also the model of a new sequence. Invention 4's bars 13 to 16 (the pattern a fourth lower) are therefore not reported as a second two-statement sequence.
- **`in_key?` reads the key signature**, so a sequence inside a passage that has already modulated reads as out of the key, and a raised leading tone does too. Good enough for an exercise in a stated key; a reading by `KeyFinder` regions is a later refinement.
- **`transposition: 1` or `8` can never be met**, since a unison or octave restatement is not a sequence. The shared settings accept the values; the guideline does not refuse them.
- **Figuration in a whole piece.** The prototype finds 244 sequences in the thirty voices of the fifteen inventions, 158 of them two statements long and 15 of four or more. The specs assert the episodes, not the absence of everything else.
- **Float fitness.** A score of exactly 1 must produce no mark. `statements_fit` is capped with `min`, and every other factor is 1 in the adherent case.
- **Cost.** `SequentialPassage` and `AvoidOverlongSequences` each build a finder for each voice graded. On an exercise that is milliseconds; measure CPU time on Invention 1 before deciding whether to share one.
- **Eighteenth-century guide.** Its open question asks whether the imitation and sequence guides get versions on its base. Both sequence guidelines are plain items any harmony leaf can add; nothing here ties them to free species.

## Review

Reviewed 2026-11-28 at `4304d3dc` by an independent reader who neither planned nor built the story. Fixes from the review run through `4e92ffd4`. Nothing blocks `finish`.

### Acceptance criteria

| Criterion | Verdict | Evidence |
| --- | --- | --- |
| `SequenceFinder` and `Sequence` report model, statements, offset, step, real or free, in key, match | ✅ | `lib/head_music/analysis/sequence.rb:9`, `sequence/statement.rb:8`, `sequence_finder.rb:11`; `spec/head_music/analysis/sequence_finder_spec.rb:36`, `sequence_spec.rb`, `sequence/statement_spec.rb` |
| Two statements are enough | ✅ | `sequence_finder/reading.rb` (`sequences`); `sequence_finder_spec.rb:97` |
| Model of three notes, two pitches, the shortest the passage repeats | ✅ | `sequence_finder.rb:60` (`chosen`), `:76` (`model_enough?`); `sequence_finder_spec.rb:80`, `:161` |
| Unison and octave are repetition; trill, Alberti, repeated notes, scale, two-note figures are not sequences | ✅ | `sequence_finder.rb:50`; `sequence_finder_spec.rb:112`, `:139`. Probed again with a fuzzer: see below |
| Melodic and contrapuntal sequences; companions named with the statements they share | ✅ | `sequence_finder/accompaniment.rb`; `sequence_finder_spec.rb:339` to `:461` |
| Statements follow one another directly | ✅ | `sequence_finder/reading.rb` (`continues?`); `sequence_finder_spec.rb` "restated after other material", `:279` |
| Cut-short last statement from the third on; a changed note lowers the match; a broken-off second statement leaves nothing | ✅ | `sequence_finder_spec.rb:182`, `:204` |
| Any voice, any number of voices | ✅ | `sequence_finder_spec.rb:469` |
| Bach's inventions 1, 4, 8, and 10 through the gem's readers | ✅ | `spec/head_music/analysis/sequence_finder_inventions_spec.rb`; every row checked against the scores, below |
| `SequentialPassage.with(statements:, offset:, kind:, transposition:, direction:)`, proportional, nothing disqualifies | ✅ | `lib/head_music/style/guidelines/sequential_passage.rb:17`, `guideline/sequence_settings.rb`; `sequential_passage_spec.rb`, `sequence_settings_spec.rb` |
| A melodic sequence over a free bass earns full credit | ✅ | `sequential_passage_spec.rb:25` |
| Both voices marked alike | ✅ | `sequential_passage.rb:63`; `sequential_passage_spec.rb:35`, `:57` |
| `AvoidOverlongSequences` from the fourth statement, citing Kennan | ✅ | `avoid_overlong_sequences.rb:10`; its spec's header. The quotation and page 16 match the archive.org text |
| Composite `free_species_with_sequence` and leaf `free_species_with_sequence_harmony`, options passed through | ✅ | `lib/head_music/style/guide.rb:29`, `:61`; `guides/free_species_with_sequence_harmony.rb`; `composite_guide_spec.rb:254`. The story's own `.with(...)` call runs |
| The instruction says the guide asks for a sequence on purpose | ✅ | `lib/head_music/locales/en.yml` (`guides.free_species_with_sequence.instruction`) |
| Strings in every locale, held by `TAUGHT_LEAF_GUIDES` | ✅ | `spec/head_music/style/guide_strings_spec.rb:93`; the five locale files. One Russian sentence reworded in review |
| CHANGELOG entry under Unreleased | ✅ | `CHANGELOG.md`, extended in review for the finder fixes |

### The Bach expectations

Read independently of the planning prototype. No. 1 from the repository's LilyPond source; Nos. 4, 8, and 10 from a fresh download of the Mutopia sources, decoded with a small relative-pitch reader written for this review and compared with the kern fixtures note by note: pitch, bar, and duration are equal in both voices of all three (81 and 70, 87 and 76, 71 and 56 notes). The kern files carry only the gem writer's two reference records and no Humdrum-encoded text.

All twelve pinned rows hold as a musician hears them:

- No. 1, bars 3 to 4: the eight-note model off the beat is the inverted motive itself, which begins after a sixteenth. Four statements, each a third lower.
- No. 1, bars 9 to 11: two whole statements a step higher and a third that dissolves into the next sequence, whose model it becomes.
- No. 4, bars 5 to 10: three statements two bars long, a step lower each. The model starts on the second sixteenth because bar 5 opens with the subject's own D where bars 7 and 9 open with a different note; a listener hears three two-bar statements either way.
- No. 4, bars 11 to 16, lower: down a second and then down a fourth. Two statements, as decision 3 has it.
- No. 8, bars 4 to 6 and 5 to 7: the bar is the model; the beat repeats at one pitch.
- No. 10, bars 4 to 6: both voices, three statements.

One thing a caller should know and no spec pins: the step's quality is read at the first move two statements share. The lower voice of No. 4 from bar 6 is reported as an augmented second down (C♯4 to B♭3) where the sequence falls by major seconds. The guideline compares by simple number, so it does not matter there.

### Findings fixed

Each was reproduced first, and each fix leaves every pinned Bach reading and the corpus snapshot unchanged.

1. **A slice that keeps none of the model's intervals was taken as a statement** (`9bfe2e7d`). Three statements of F G F G F were read as four statements of F G F, the last two upside down, and `AvoidOverlongSequences` marked a fourth statement that is not there.
2. **A lead-in that echoes the end of the model lost the sequence** (`1720118c`). `g f e | c e g f e | d f a g f | e g b a g` was reported as two statements of six notes down a second and three of four up a third. The stretch began at the lead-in and was cut from there. A stretch is now also read from each note a changed move leads to, and of equal readings the one whose statements match the model most is kept. The statement spec's "changed rhythm" example dropped a note and was measuring a different pattern; it now changes the rhythm only.
3. **A figure repeated and then moved** (`61a8bd0f`). `c e d c | c e d c | d f e d | e g f e` was read as two statements of the pair, which `SequentialPassage` scored at 0.64. The last statement of a repetition can now be the model of what follows.
4. **Artifact 1, the pickup that keeps its pitch** (`968ca3af`). Reproduced at 0.611. Two stretches of one model length that share notes, are cut at the same notes, and each hold a model and a whole restatement are now one stretch. Three statements score 0.889; the remaining discount is the pickup, a changed note in each restatement.
5. **Artifact 2, the whole statement after a changed one** (`268db137`). Reproduced: the third statement cut at six of eight notes, match 0.71. A stretch now runs on while the line keeps the moves of its first model. The third statement is whole at 1.0 and the passage scores 0.952.
6. **Russian** (`3505c653`): "это требует её намеренно" left "это" standing for the guide.
7. `d794bc5f` puts the two move comparisons in `Stretch`; `4e92ffd4` extends the CHANGELOG.

The first join attempt for artifact 1 joined every pair of touching stretches and broke No. 1's bars 9 to 11 and the corpus counts, by making whole restatements out of fragments. Requiring each stretch to hold a whole restatement is what keeps decision 4.

Cost in CPU time after the fixes: every sequence of Invention 1 in 0.07 s, and 800 notes of Alberti figuration in 0.7 s, as before. Reading a stretch from every note of its model took 26 s on the figuration and was replaced by the changed-move rule.

### Findings left as judgment calls

1. **A pickup that keeps its pitch, with no rests.** `G c e d | G d f e | G e g f` holds no sequence. Half of each statement's moves disagree, so the matcher never holds a whole restatement, and completing one from three notes of four is what decision 4 measured and refused.
2. **An altered statement followed by more.** In `c e d c | d f e d | e g e e | f a g f` the fourth statement is whole and is not found: nothing compares it with the model once the third has broken the stretch. Fixing it means matching against the model, a second matcher.
3. **A changed rhythm in a short model.** `c3 d e2 | d2 e2 f2 | e3 f g2` holds no sequence, because a move agrees only when its span does.
4. **A lead-in at the sequence's own level joins it.** `d c B | c e d c | d f e d | e g f e` is four statements, the last cut short, and trips `AvoidOverlongSequences`. A listener may hear three and a lead-in.
5. **`transposition: 1` and `8` are accepted and can never be met.**
6. **The flay block (mass 32) between `ImitationFinder#preferred` and `SequenceFinder#chosen`.** Fine as is: three lines each, with different ranking and covering rules.
7. **`ImitationSettings.choice` is a general validator living on the imitation settings.** It reads oddly from `SequenceSettings` and is not worth a class of its own.

### The four corpus rows that grade higher

Harmless. In `fux_first_species_examples-7` the counterpoint does state A3 B♭3 G3 A3 and then E3 F3 D3 E3, a real two-statement pattern, credited two thirds, which is the mean of that exercise's primaries; the grade rises by 0.003 because the adherent `AvoidOverlongSequences` joins a secondary tier holding a 0.146. In the triple-meter exercise the sequence item scores 0.833 for the chance sequence the corpus spec excludes by name, and the rise again comes mostly from the added adherent secondary item beside items at 0.02 to 0.24. Neither is credit for a sequence that is not in the notes.

### Probes

A fuzzer built about 6,500 constructed sequences (a random model of three to seven notes, two to five statements, steps of a second to a fourth either way, with up to three unrelated notes before). After the fixes every miss is by design: two statements of a scale fragment, a two-note model, one pitch, or a model that is itself a figure and its restatement at the sequence's own step, which is read at the figure. Hand probes covered scales, broken thirds, trills, Alberti figures, repeated notes, rests, ties, cut-short and altered statements, changes of step, real and free, keys, three voices, and companions.

### Validation

At `4e92ffd4`:

- `bundle exec rake validate`: **exit 1**, from RuboCop alone. Its eleven offenses are all in the untracked planning scratch under `user-stories/tmp/sequence-prototype/`, which the task lints because it lints the working tree. The specs passed (20,148 examples, 0 failures). The steps it did not reach were run by hand: RuboCop over every tracked file, no offenses; `rake bundle:audit:check`, exit 0; `rake rubycritic`, exit 0, score 83.26, no file graded D or F.
- `bundle exec rake spec`: exit 0. Line coverage 99.79%, branch 95.42%.
- `MUSESCORE_FIXTURES=1 bundle exec rake oracles`: exit 0. 289 examples, 0 failures, 205 pending.

## Learnings

### What went well

- **Checking the prototype's Bach rows in the score before writing the specs**, as the imitation story asked, made them evidence: all twelve held, and the built finder agreed with every row on its first run.
- **A fuzzer of constructed sequences found what the hand examples and the inventions did not.** About 6,500 random models (three to seven notes, two to five statements, steps of a second to a fourth either way, unrelated lead-in notes) exposed five misreadings of plain three-statement sequences, each a few lines to fix, with every pinned Bach reading and the corpus snapshot unchanged. Run it while implementing a finder, not in review.
- **Mutation fail-checks caught dead plan logic.** The plan's model choice sorted by whole statements, then notes in them, then model length; with the first key tied the second decides the third, so the third could never apply. "Every slice already in the chain is whole" was unreachable too. Removing each changed nothing, so both went.

### What was surprising

- **Building on `ImitationFinder`'s matcher leaves seam artifacts.** The matcher compares each statement with the one before, not with the model, so a whole statement after an altered one is lost, and a pickup that keeps its pitch is one sequence with rests between statements and none without them, because of `Matcher::Sweep#entry_move`. The remaining fix is matching against the model, which the story's "no second matcher" rule kept out.
- **Mean match and summed match choose different readings.** Ranking readings by mean match preferred two exact statements to two exact and a cut-short third, and unpinned Invention 1's bars 9 to 11. The sum, the quantity `SequenceSettings#statements_fit` counts, keeps them.
- **Joining every pair of touching stretches made whole restatements out of fragments**, breaking Invention 1 and the corpus counts. A join holds decision 4 only when each stretch already holds a whole restatement.
- **Adding a guideline can raise a grade.** Four corpus rows graded higher on the new harmony leaf than on `free_species_harmony`: the always-adherent `AvoidOverlongSequences` joined a secondary tier of items scoring 0.02 to 0.24, and a partly met sequence item scored above weak primaries. Predict a new leaf's grades against the tier means, not as a uniform drop.
- **`rake validate` lints the whole working tree, untracked files included.** It exited 1 on eleven offenses in the planning prototypes under `user-stories/tmp/`, though every tracked file was clean. `.rubocop.yml` now excludes `user-stories/tmp/**/*` (`26334e2d`), which also makes a bare `rubocop -a` safe for that scratch.

### What to do differently next time

- **Plan the comparison a repeated-pattern finder makes against its model**, not only against the statement before; an analysis built on a pairwise matcher inherits the matcher's view of what continues.
- **For every sort key or clause in a plan, name the example it decides** before building it; a key that no example can reach is a sign the ordering was not thought through.
