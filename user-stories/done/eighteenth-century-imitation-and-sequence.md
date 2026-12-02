<!--
metadata:
  created_at:   2026-11-29T17:20:09-08:00
  activated_at: 2026-11-30T18:49:48-08:00
  planned_at:   2026-11-30T19:12:38-08:00
  finished_at:  2026-12-02T10:57:38-08:00
  updated_at:   2026-12-02T10:57:38-08:00
-->

# Story: Eighteenth-Century Imitation and Sequence

## Summary

AS a consumer of the gem grading an invention-style exercise
I WANT the eighteenth-century guide to ask for an imitative opening and a sequence
SO THAT one guide can state what an invention needs, where today only the free species guides can ask for either and never for both

## Acceptance Criteria

### The sequence finder on a whole invention

- A spec pins every sequence `SequenceFinder` reports in Invention 1, each read in the score, and asserts the list is exactly those: a new reading fails and so does one that disappears
- Two statements are a sequence only when the second keeps every interval of the model, or every one after a pickup that keeps its pitch. `B4 A4 G4 F♯4 | E4 G4 F♯4 A4` (upper voice, bar 5) and `C4 B3 A3 G3 | F♯3 A3 G♯3 B3` (lower voice, bar 13) are no longer reported
- Bars 19 to 20 of the upper voice read as the motive rising by thirds, three statements from `C5 D5 E5 F5 D5 E5 C5 D5` at 19:1:240, the last breaking off before its final note, where Bach leaps to C6. The motive on D and then on C that leads into it (bars 18 to 19) does not become part of another reading that hides it
- The pinned readings of Nos. 4, 8, and 10 are unchanged, or each change is read in the score and stated
- The chance-sequence counts in the species corpus are measured again and the corpus snapshot regenerated, with every moved row read

### Configuration

- `eighteenth_century_harmony` and `free_species_harmony` take `imitation:` and `sequence:`, each a Hash of that guideline's settings, and add `ImitativeOpening` or `SequentialPassage` to their primary tier when given. An empty Hash asks with the guideline's defaults
- `Guide.get("eighteenth_century_counterpoint").with(imitation: {offset: 1, kind: :tonal}, sequence: {statements: 3, direction: :descending})` passes each Hash to the harmony leaf, and so does `Guide.get("free_species")`
- A Hash's keys may be Strings or Symbols and configure the same guide either way. A key the guideline does not take raises `ArgumentError` naming it, and so does a value that is not a Hash
- With `sequence:`, `AvoidOverlongSequences` joins the secondary tier. `limit:` in the Hash sets its limit; left out, the limit is the statements asked for and never below three; `limit: nil` leaves the item out. A limit below the statements asked for raises
- A guide configured with neither Hash has the items it has today
- A caller who changes a Hash after configuring does not change the guide

### The free species keys

- `free_species_with_imitation_harmony` and `free_species_with_sequence_harmony` stay registered, as `free_species_harmony` configured with `imitation: {}` or `sequence: {}`, and the two composites built on them stay too. Their items, names, instructions, translations, and corpus rows are unchanged. The two guide classes are removed
- Their flat keywords are gone: `Guide.get("free_species_with_imitation").with(offset: 1)` raises, and `.with(imitation: {offset: 1})` replaces it
- A registered configuration configured further keeps its name and instruction

### Strings and CHANGELOG

- No new string. A configured guide keeps the instruction it is configured from, and the added items carry their own, which are already translated
- CHANGELOG under Unreleased: the entries for the unreleased free species guides are revised in place, with new entries for the configuration and the finder

## Notes

Proposed by the planner of [eighteenth-century-two-voice-counterpoint-guide](../done/eighteenth-century-two-voice-counterpoint-guide.md) on 2026-11-28.

### Why Hashes

Separate leaves, as the free species guides have, cannot ask for both, and an invention wants both. Flat keywords collide: `offset:`, `kind:`, and `transposition:` belong to both guidelines.

### What is already done

`AvoidOverlongSequences.with(limit:)` exists and the free species sequence guide uses it (2026-11-29). `ImitativeOpening` takes `kind: :tonal` and scores a tonal answer in full.

### Tried and dropped

Adding bar 18 to the opening fixture of Invention 4 (2026-11-29). It explains the F4 at 17:3:240, and the fixture's new last note, the bass D2 at 18:3:240, is then marked instead: a passing tone to the E2 of bar 19. Bars 19 to 26 offer no stop where both voices come to rest, so the excerpt keeps its one named exception.

### Decisions from planning (2026-11-30)

Measured at `4d0a3176` with throwaway scripts outside the repository. Rob chose decisions 1 to 4; the rest follow from the code.

1. **The finder is fixed in this story.** The whole-invention check was done while planning. `SequenceFinder` reports 14 sequences in Invention 1 (`music_xml/bach_invention_01.head_music.musicxml`). Read against `lily_pond/bach_invention_01.ly`:
   - five are pinned already (bars 3 to 4 in both voices, bars 9 to 11 and 11 to 12 in the lower, 11 to 12 in the upper);
   - four more are right: upper 9:1:000 (the bar restated a step higher), upper 13:3:000 (`E5 D5 C5 E5 | D5 C5 B4 D5`), upper 15:1:240 and lower 15:3:240 (the two-bar model of bars 15 to 18, a step lower);
   - two are false: upper 5:3:000 and lower 13:3:000, the four notes before a run of broken thirds read with the first four of the run, the "restatement" keeping one interval of three (statement match 0.67);
   - two misread one passage: upper 18:1:720 (ten-note model, second statement 0.78) and upper 19:2:480 (six-note model "up a fourth", statements 1.0, 0.9, 0.7, the third beginning on the pitch of the second). The score has the motive on D (bar 18), on C (19:1:240), on E (19:3:240), and on G (20:1:240);
   - one is open: lower 19:1:000, `A3 B♭3 A3 G3 | F3 D4 C4 B♭3 | A3 F4 E4 D4`, three statements at 0.83 that move with the upper voice's three. `F3 D4 C4 B♭3 | A3 F4 E4 D4` restates exactly. Step 1 decides which the score supports.
2. **Free species takes the same Hashes, and its four keys stay as registered configurations.** `free_species_with_imitation` and `free_species_with_sequence` are not in v24.0.0, and BardTheory at `53f0eca` names neither, so nothing released changes. Shipping flat keywords on them beside Hashes on the eighteenth-century guide would make the alignment a breaking change later.
3. **`limit:` is a key of the sequence Hash, and `nil` leaves the item out.** Invention 1 has two sequences of four statements, so `sequence: {}` grades `AvoidOverlongSequences` 0.618 in both voices. `statements: 4` clears it and then scores a sequence of three statements 0.75. `{statements: 3, limit: 4}` asks for three and allows four.
4. **String and Symbol keys are read alike, and an unknown key raises.** Today `ImitativeOpening.with("offset" => 1)` returns the unconfigured guideline with no error, and a Hash read back from a JSON column has String keys. The composite already refuses a String key at the top level (`Free Species With Imitation takes no option: offset`); that stays.
5. **No new string.** `Configured#instruction` already borrows the instruction of the guide it configures, and the imitation story's decision 9 keeps settings out of sentences. `eighteenth_century_counterpoint` configured for an invention says what it says today, and the items `ImitativeOpening` and `SequentialPassage` say the rest.
6. **`Sequence#in_key?` is no limit here.** No guideline reads it (`grep in_key lib/head_music/style` finds only `Diatonic`'s own notes).
7. **A registered configuration needs to remember its key.** `Guide.get("arch_contour_melody").with(minimum_melodic_intervals: 3).display_name` is "Contour Melody" today. As configurations, the free species leaves would lose "opening in imitation" from their instruction the same way once `bars:` is added, where the classes keep it. `Configured` gets `configured_from`, as `CompositeGuide` has.

### Settled while building (2026-11-30)

1. **The pickup that keeps its pitch stays a two-statement sequence.** The plan's rule, an exact restatement, broke a reading the sequence story pinned on purpose: `G C E D`, then `G D F E`. The restatement keeps every interval, or every one after a first note that keeps its pitch.
2. **A scale surfaced once the looser readings were gone.** Fux's figure 55 opens `D4 E4 F4 G4 A4 B4 C5 D5`, which a reading cut from a longer stretch called four notes restated a fifth higher. The finder refuses a reading that is one interval in one note value from end to end.
3. **Bars 18 to 20 had one cause, not three.** The chain of statements was greedy: the motive on C went to the pair D, C, so C, E, G were never read together. The second of two statements is now also read as the model of what follows, and the reading ranked first keeps the statement they share. Only a pair hands its statement on: a chain of three keeps its last, as before, and so Invention 4's left hand still reads bars 11 to 14 and not 13 to 16.
4. **Tried and dropped: beginning a reading one model before each changed move** (`Stretch.measured`). It found bars 19 to 20, and also bars 13 to 16 of Invention 4 at the fourth and a new chance reading in figure 55. The change in `Reading#chains` finds the first without the others.
5. **The third symptom was no fault.** A statement's step is the transposition most of its notes share, so a statement with two notes changed can begin on the pitch of the one before it. The ranking now sets such readings below one that holds its model.
6. **Ranking by the run of intact statements, not by their count or their notes.** By count, a model whose halves resemble each other reads at half its length with every other statement changed. By notes, a longer model that takes in an unevenly spaced statement beats three exact short ones. `spec/head_music/analysis/sequence_finder_spec.rb` has an example for each.
7. **The lower voice in bars 19 to 20 is pinned from 19:1:480**: `B♭3 A3 G3 F3`, `D4 C4 B♭3 A3`, `F4 E4 D4`, four notes down the scale and a leap of a sixth, twice whole. The reading from the downbeat needed a changed first note in both restatements.
8. **One reading is new**: upper 13:4:240, `C5 B4 D5 C5` and `A5 G♯5 B5 A5`, two exact statements a sixth apart, found by cutting the line a note later. It is in the notes and nothing in the score sets it apart; the spec says so.
9. **Measured after the finder changes** (`26bf644c`): the species corpus holds 15 chance sequences in 12 voices, down from 17 in 14, and at two notes 26 with seven of three statements. (Corrected 2026-12-01: this said 25, down from 27 with nine. 25 was the count at `5150f295`; `26bf644c` added two statements of `F4 E4` at 10:2:000 in Fux's figure 86a. Measured again before both finder commits, at `4146aea5`, two notes gave 29 in 24 voices with seven of three statements.) Eight snapshot rows fell, both voices of Fux's figures 55 and 85a under the two sequence guides. The fuzzer's unread plantings fell from 215 of 6,500 to 203, with none new.
10. **The registered configurations sit after the guide they configure**, not at the end with the contour guides: the corpus snapshot is compared in registry order.
11. **`configured_from` is always kept**, also when a later `with` overrides what the registered configuration set: `arch_contour_melody.with(contour: :valley)` still displays as the arch guide. A result equal to a registered configuration takes that key instead.
12. **`rake validate` was failing on `main`**: `eighteenth_century_dissonance_treatment.rb` had passed RubyCritic's limit for a C in `1c0239e2`. `DiatonicInterval#tritone?` takes the test the guideline held (`a8907f59`).
13. **A configured guide is named from its options, not from where it was configured** (after review, `54ad386c`). It takes the name and instruction of the one registered configuration whose options it holds, a Hash of settings perhaps with more settings. This replaces decisions 7 and 11: `Configured#configured_from` is gone, and Rob chose the strict rule, so `arch_contour_melody.with(minimum_melodic_intervals: 3)` is "Contour Melody", as in v24.0.0. A configured composite keeps the name it came from only while each member keeps its own; equal composites may still display different names, as v24.0.0 pins.
14. **Decision 3's claim about Invention 4 no longer held.** With the share rule in place, the pair-only hand-on decides no reading in the inventions or the corpus. It decides lines with two-note models, where a chain of three would otherwise lose its last statement to a longer chain after it; `7e00c6fc` pins one.
15. **`pickup_kept?`'s guard against two-note models decided nothing** in the corpus, the inventions, or 2,700 fuzzed lines with two-note models, and is gone (`2db3c9e6`).
16. **The hand-on re-entered the chain it handed on.** After a pair, the loop read the chain from the pair's second statement and then restarted inside it, so that chain's last two statements were read again as a pair and handed their last statement on, past the rule that a chain of three keeps its last. The loop now carries on from the handed-on chain. On a constructed line (a pair, three by thirds, four falling by step) the thirds read whole; the falling sequence then begins one note early, on the last note of the thirds, as it already did without the pair: the two cuts tie on every key, and no tie-break tried keeps the Bach pins. No invention or corpus reading moves.
17. **Settings are held canonically** (finding 5). `with` stores each Hash as the guideline reads it: Symbols, interval numbers, bars as an Integer or Float, durations by name, and no setting left at its default, `limit:` included. String and Symbol values configure equal guides, `options` survives a JSON round trip, and `{statements: 3}` finds the registered key as `{}` does. `ImitationSettings` reads a Float of bars through `rationalize`, so a third of a bar comes back as 1/3. Rob chose to drop the defaults.
18. **A composite built by `with` is named from its members** (second review, finding 5). Decision 13 kept the name a composite was configured from while each member kept its own, so the name depended on the origin: `free_species.with(imitation: {offset: 1})` joined its members' names while the equal guide from `free_species_with_imitation` kept that key's, and imitation with a sequence was "Free Species" from the plain guide and the joined names from either other key. It now takes the name of the registered composite whose members display the names its own do, wherever it came from. `free_species_with_imitation.with(sequence: {})` is "Free Species", and equal composites built by `with` display alike. One composed directly with `CompositeGuide.new` still displays its members' names joined, as v24.0.0 pins. Rob chose this over pinning the asymmetry.

### Measured on Invention 1 (prototype numbers, to be confirmed in the specs)

With a scratch subclass adding the items, composite grades for the upper and lower voice:

| Configuration | Upper | Lower |
| --- | --- | --- |
| none | 0.9227 | 0.9437 |
| `imitation: {}` | 0.9491 | 0.9628 |
| `sequence: {}` | 0.9179 | 0.9320 |
| `imitation: {}, sequence: {}` | 0.9313 | 0.9418 |
| `imitation: {}, sequence: {statements: 4}` | 0.9621 | 0.9722 |

`ImitativeOpening` scores 1.0 by default and under `kind: :real`, and 0.618 under `kind: :tonal`: the answer in bar 1 is at the octave. `SequentialPassage` scores 1.0 at three and at four statements, and 0.889 when asked to ascend. The finder fixes may move the last number.

### Downstream

BardTheory holds guide options in Ruby constants beside the registered key (`CounterpointAnalysisService::GUIDE_OPTIONS_BY_SPECIES`) and has not adopted the imitation or sequence guides. When options move into a JSON column, each Hash survives it: values are numbers, strings, lists of strings, or `null`. That holds for the `imitation:` and `sequence:` Hashes in a guide's own `options`, which are canonical (settled 17), and not for a `bars:` Range, which JSON writes as the String "8..12" and `BarCount` refuses, as it did before this story; a consumer that writes the Hash it passed in should store a fraction of a bar as a Float, not a Rational, which JSON writes as "1/2" and the guide reads back as a half note.

## Implementation Plan

### Approach

Finder first, then configuration. The finder's two faults are in how a reading is admitted and ranked, not in the matcher, so each is a small change proved against the Invention 1 pins, the species corpus, and a fuzzer. The configuration is one module that reads the two Hashes into items, used by both harmony guides, after which the two free species subclasses become registry entries. The closest existing pattern is `FreeSpeciesWithSequenceHarmony.items_by_tier` for the items and `CONTOUR_CONFIGURATIONS` for a registered configuration.

One cause per commit: the pins, each finder fix with its snapshot, the configuration, the registry change, the CHANGELOG with whichever commit it describes.

### Step 1. Pin Invention 1 whole

`spec/head_music/analysis/sequence_finder_inventions_spec.rb`

- Add rows to the table for upper 9:1:000, upper 13:3:000, upper 15:1:240, and lower 15:3:240, each with the bar read in `spec/fixtures/notation/lily_pond/bach_invention_01.ly` named in its comment.
- Add the row the score supports at bars 19 to 20, upper voice: model `C5 D5 E5 F5 D5 E5 C5 D5`, ascending third, statements at 19:1:240, 19:3:240, 20:1:240. It fails until step 3.
- Read lower bars 19 to 20 in the score and pin either the three statements from 19:1:000 or the two exact ones from 19:3:000, saying why in the comment.
- Replace "finds sequences" under "with the whole of No. 1" with an example that the finder reports exactly the pinned positions, voice by voice. It fails until steps 2 and 3.
- Commit the rows that pass today on their own; the failing ones land with the fix that turns them green.

### Step 2. Two statements need an exact restatement

`lib/head_music/analysis/sequence_finder/reading.rb`

- `Reading#sequences` admits a chain when two of its statements are `complete?`, which reads length and not agreement. Admit a chain of two only when the restatement keeps every interval of the model; a chain of three or more keeps today's rule.
- Before the edit, copy aside the output of a scratch script listing every sequence in the four invention fixtures and the 88 corpus voices, then diff after. Expected to vanish in Invention 1: upper 5:3:000, lower 13:3:000, upper 18:1:720. Read anything else that moves.
- `spec/head_music/analysis/sequence_finder_spec.rb`: a constructed line with the bar 5 shape holds no sequence; the same line with the second statement exact holds one. Delete the new clause and confirm the first example fails.
- `spec/head_music/analysis/sequence_finder_corpus_spec.rb`: re-measure "two statements by chance in about one voice in six" and the 17-in-14 count, and rewrite the numbers and the sentence if they move.

### Step 3. An exact reading outranks a looser one with more statements

`lib/head_music/analysis/sequence_finder.rb`, and `sequence_finder/stretch.rb` if the reading is never produced

- `chosen` ranks first by the count of full-length statements, so the six-note reading of bars 19 to 20 (three statements, two of them changed) beats the eight-note reading with two exact statements. Rank by statements that restate the model exactly before statements that are merely whole in length. For each sort key kept, name the example it decides; drop any key no example reaches.
- No candidate begins at 19:1:240 with an eight-note model moving up a third, though one begins there as the second statement of the D-then-C pair. Find where `Stretch.measured` or `Reading#chains` loses it, and fix it there.
- The six-note reading's third statement begins on the pitch of its second, yet `Reading#continues?` accepted it as the same step. Find what `Statement#steps` measures when notes are changed, and pin a constructed example that a statement at the same level ends the chain.
- Specs: the bars 19 to 20 row from step 1; a constructed line of a motive stated twice a step apart and then three times rising by thirds, read as two sequences that share the middle statement.
- Rebuild the sequence story's fuzzer in the scratchpad (random models of three to seven notes, two to five statements, steps of a second to a fourth either way, unrelated lead-in notes) and run it before and after steps 2 and 3. Every plain three-statement sequence must be found whole.

### Step 4. Snapshot after the finder

- `rake style:snapshot_corpus_fitness`, once after step 2 and once after step 3, so each capture has one cause. Only rows of the two sequence guides and their composites can move. Read each moved row's voice as a melody and record the measuring commit and the count in the commit message.

### Step 5. Read the two Hashes

New `lib/head_music/style/guides/imitation_and_sequence.rb`, required in `lib/head_music.rb` before `free_species_harmony`

- A module the two harmony guides extend. It answers the items to add for a pair of Hashes: `ImitativeOpening.with(**settings)` and `SequentialPassage.with(**settings)` for the primary tier, and the `AvoidOverlongSequences` item for the secondary.
- Normalizing a Hash: `nil` stays `nil`; anything else that is not a Hash raises; keys become Symbols; a key given as both String and Symbol raises; a key outside `ImitativeOpening::SETTING_NAMES`, or outside `SequentialPassage::SETTING_NAMES` plus `:limit`, raises naming the Hash and the key. Values are left to the settings classes, which already validate them.
- The limit: no `limit` key gives `[statements, AvoidOverlongSequences::DEFAULT_LIMIT].max`, moved here from `FreeSpeciesWithSequenceHarmony.overlong_limit`; an Integer gives that limit and raises when it is below the statements asked for; `nil` gives no item.
- It overrides `with` to normalize the two Hashes before `super`, so a guide configured with String keys equals one configured with Symbols and is found under the same registered key.

### Step 6. The two harmony guides

`lib/head_music/style/guides/eighteenth_century_harmony.rb`, `lib/head_music/style/guides/free_species_harmony.rb`

- `items_by_tier(bars: nil, imitation: nil, sequence: nil)` in both, the added items after the guide's own primaries and after its own secondaries, `BarCount` last as now.
- Before the edit, copy aside `Guide::ALL.to_h { |guide| [guide.key, guide.items_by_tier] }` as inspected text and diff after step 7: every registered guide's items must be identical.
- Update each class comment's "Configured with" sentence.

### Step 7. `Configured`: copied options and `configured_from`

`lib/head_music/style/guides/configured.rb`

- Copy and freeze Hash and Array option values, not the objects inside them: `LEARNINGS.md` records that deep-freezing breaks lazily memoizing rudiments, and `transposition:` may hold a `DiatonicInterval`.
- `configured_from`, set by `with` to the key of the registered configuration it started from, read by `display_name` and `instruction` when the guide has no key of its own. Not part of equality, as in `CompositeGuide`.
- This changes one behavior outside the story: a contour guide configured further keeps "Arch Contour Melody". Pin it and say so in the CHANGELOG.

### Step 8. The registry

`lib/head_music/style/guide.rb`, `lib/head_music.rb`

- Remove `FreeSpeciesWithImitationHarmony` and `FreeSpeciesWithSequenceHarmony` from `GUIDE_CLASSES`, delete their files and requires, and register the two keys beside `CONTOUR_CONFIGURATIONS` as `FreeSpeciesHarmony.with(imitation: {})` and `.with(sequence: {})`. `COMPOSITE_MEMBERS` is unchanged.
- `Guide.get("free_species").with(imitation: {})` now equals the registered `free_species_with_imitation` and answers its key and name. Pin it.
- Run the diff from step 6 and `rake style:snapshot_corpus_fitness`; the snapshot must not change.

### Step 9. Guide specs

- `spec/head_music/style/guides/eighteenth_century_harmony_spec.rb`: each Hash adds its item to the primary tier; both together; neither leaves the tiers as they are; settings reach the guideline; String keys equal Symbol keys; an unknown key, a key under the wrong Hash (`direction:` under `imitation:`), and a non-Hash each raise with the key named; the four limit cases; a Hash changed after configuring; the composite passes both Hashes to the harmony leaf and none to the melody leaf. A constructed two-voice passage that opens in imitation and holds a sequence grades 1.0 under `imitation: {}, sequence: {}`, and each item is marked alone when its feature is rewritten.
- `spec/head_music/style/guides/free_species_harmony_spec.rb`: the same configuration examples, briefly, and both Hashes at once.
- `spec/head_music/style/guides/free_species_with_imitation_harmony_spec.rb` and `free_species_with_sequence_harmony_spec.rb` describe classes that no longer exist, and `RSpec/SpecFilePathFormat` ties a path to its class. Move their examples into `free_species_harmony_spec.rb` under a context for each registered key, with `.with(offset: 1)` rewritten as `.with(imitation: {offset: 1})`, and add that the flat keyword raises.
- `spec/head_music/style/guides/configured_spec.rb` (or where `Configured` is specified today): copied options, `configured_from`, the contour name.
- `composite_guide_spec.rb`, `base_spec.rb`, `guide_spec.rb`, `guide_species_diagonal_spec.rb`: update what names the two classes or their flat keywords.
- `spec/head_music/style/guide_strings_spec.rb`: the canary stays at 76 and `TAUGHT_LEAF_GUIDES` is unchanged. A change in either means a string was added.

### Step 10. Bach under the configured guide

`spec/head_music/style/guide_eighteenth_century_inventions_spec.rb`

- Invention 1 under `eighteenth_century_counterpoint.with(imitation: {}, sequence: {statements: 3, limit: 4})`: `ImitativeOpening`, `SequentialPassage`, and `AvoidOverlongSequences` are adherent in both voices.
- Under `sequence: {}`, `AvoidOverlongSequences` marks exactly the fourth statements: upper 4:3:240 and lower 12:3:240.
- Under `sequence: {limit: nil}` the guide holds no `AvoidOverlongSequences` item.
- Under `imitation: {kind: :tonal}` the opening is discounted and names the kind, since Bach answers at the octave.
- The three openings (Nos. 4, 8, 10) under `imitation: {}, sequence: {}`: both items adherent. No. 10 under `kind: :tonal` scores in full.
- These expectations come from the planning prototype. Check each against the score before writing it.

### Step 11. CHANGELOG

`CHANGELOG.md`, written from the captured diff

- Revise in place the Unreleased entries for the two free species guides (their `.with` examples and "a guide of its own"), for `AvoidOverlongSequences` (who raises the limit), and for `SequenceFinder` (two statements, ranking).
- Add: the two Hashes on both harmony guides with the key rules and `limit:`; `Configured#configured_from` with the contour name under Changed; the count of corpus rows moved by the finder fixes.
- Nothing is **Breaking** against v24.0.0: every changed key is unreleased, and the contour name is a fix.

### Step 12. Validate

- `bundle exec rubocop -a lib spec`, `bundle exec rake validate` judged by its exit status, then `bundle exec rake spec` for coverage.
- `Reading`, `SequenceFinder`, and the new module are small; check the RubyCritic grade of each touched file all the same.

### Data model changes

None in the content model. Guide options gain two Hash-valued keys on two guides; two guide classes become registered configurations; `Configured` gains `configured_from`.

### Tests

Listed in steps 1 to 3, 9, and 10. Fail checks to run by reverting or deleting, never by stash: the two-statement clause (step 2), each ranking key (step 3), the unknown-key refusal, the limit-below-statements refusal, the option copy, and `configured_from`.

### Risks and open questions

- **The depth of step 3 is unknown.** Step 2 is one clause. Step 3 has three symptoms that may share a cause or not. If the fix reaches the matcher, or unpins a reading in Nos. 4, 8, or 10 that the score supports, stop and report before going further.
- **Step 2 may remove a true two-statement reading whose second statement Bach altered.** The diff of all readings before and after is the check; in Invention 1 the four true two-statement readings are exact.
- **The species corpus counts will probably fall**, which changes the sentence in `sequence_finder_corpus_spec.rb` and the reason given for the default of three statements. Find every claim built on the old count: the spec, the constant's comment, the CHANGELOG.
- **A configuration equal to a registered one takes its key.** That is the registry's reverse lookup working as designed, and it means `free_species.with(sequence: {})` displays as "Free Species With Sequence". Pinned in step 8.
- **`configured_from` on a contour guide reconfigured to another contour** (`arch_contour_melody.with(contour: :valley)`) would keep the arch name. Check whether `ContourMelody` allows it; if it does, drop `configured_from` when an option the registered configuration set is overridden.

## Review

Reviewed 2026-12-01 at `5f9d2383`, by an independent agent that had not read the earlier review, and checked by reproduction. The working tree was clean and `rake validate` exits 0. This replaces the review of 2026-11-30 at `c1c932fa`, whose findings are settled in decisions 13 to 17.

### Acceptance criteria

| Criterion | Verdict | Evidence |
| --- | --- | --- |
| Invention 1 pinned whole, exactly | ✅ | `spec/head_music/analysis/sequence_finder_inventions_spec.rb:196`: seven upper and five lower positions, compared with `eq` |
| Two statements need an exact restatement; bars 5 and 13 gone | ✅ | `lib/head_music/analysis/sequence_finder/reading.rb:26-43`, `spec/head_music/analysis/sequence_finder_spec.rb:118`; the exact list holds neither |
| Bars 19 to 20 read rising by thirds from 19:1:240 | ✅ | `sequence_finder_inventions_spec.rb:110`, `sequence_finder_spec.rb:296`; the exact list has nothing at bar 18 |
| Nos. 4, 8, 10 unchanged | ✅ | `sequence_finder_inventions_spec.rb:125-160`, untouched by the diff |
| Corpus counts re-measured, snapshot regenerated, moved rows read | ⚠️ | 15 in 12 pinned at `spec/head_music/analysis/sequence_finder_corpus_spec.rb:52` and measured again; eight snapshot rows moved, all under the two sequence guides. That each was read is recorded only in commit messages, and the comment's two-note count is off by one (finding 4) |
| Both harmony guides take `imitation:` and `sequence:` | ✅ | `lib/head_music/style/guides/eighteenth_century_harmony.rb:21-35`, `free_species_harmony.rb:21-39`; probed, `BarCount` last |
| The composites pass each Hash to the harmony leaf | ✅ | `spec/head_music/style/guides/eighteenth_century_harmony_spec.rb:262`; probed for both composites, the melody member unconfigured |
| String and Symbol keys alike; unknown key and non-Hash raise naming it | ⚠️ | `lib/head_music/style/guides/imitation_and_sequence.rb:88-101`; every case in the criterion holds, and a `nil` key raises `NoMethodError` instead (finding 1) |
| `AvoidOverlongSequences` and `limit:` | ✅ | `imitation_and_sequence.rb:70-84`; all the limit cases probed |
| Neither Hash leaves today's items | ✅ | `eighteenth_century_harmony_spec.rb:109`; every registered guide's items are identical at the merge base and at HEAD |
| A Hash changed after configuring does not change the guide | ✅ | `lib/head_music/style/guides/configured.rb:16, 106-112`; options are frozen at every depth, also through the composite |
| Free species keys stay as configurations; classes removed | ✅ | `lib/head_music/style/guide.rb:45-59, 73-74`; items, names, and instructions in all seven locales identical to the merge base; both constants undefined |
| Flat keywords raise; the Hash replaces them | ✅ | `spec/head_music/style/guides/free_species_harmony_spec.rb:237, 397` |
| A registered configuration configured further keeps its name and instruction | ✅ | `configured.rb:79-101`, `free_species_harmony_spec.rb:246, 406`; probed with `bars:` and with more settings on all four keys |
| No new string | ✅ | No locale file and no change to `guide_strings_spec.rb` in the diff |
| CHANGELOG revised and extended | ✅ | `CHANGELOG.md:8-75`; the counts and examples checked hold, with one sentence wider than the code (finding 6) |

### Findings

1. **A `nil` key raises `NoMethodError`, not `ArgumentError`.** `imitation_and_sequence.rb:94` asks `unknown.any?`, which is false for `[nil]`, so the key reaches `key.to_sym` three lines on. `EighteenthCenturyHarmony.with(imitation: {nil => 1})` reproduces it; `unless unknown.empty?` fixes it. JSON cannot write such a key.
2. **The fourth rank key decides nothing.** With `-whole.sum(&:match)` removed from `lib/head_music/analysis/sequence_finder.rb:72`, the 5,021 examples of `spec/head_music/analysis` and `spec/head_music/style` pass, and the reviewer's run of the whole suite passed too. Settled decision 6 and plan step 3 say each key has an example or goes; the comment above `chosen` describes this one.
3. **The repetition clause of the hand-on is unpinned.** With `|| repetition?(chain)` removed from `reading.rb:58`, the same 5,021 examples pass, yet the clause decides a reading: `c e d c|c e d c|c e d c|d f e d|e g f e|g4|]` reads three statements from 3:1:000, and by the reviewer's probe two from 4:1:000 without it. The examples at `sequence_finder_spec.rb:411, 416` repeat the figure only once.
4. **A count in a comment is stale.** `sequence_finder_corpus_spec.rb:8` says 25 sequences in 22 voices at two notes; the measure is 26 in 22, seven of three statements. Settled decision 9 carries the same 25. The example asserts only `be > 5`.
5. **Equal composites display different names, and one case is unpinned.** `Guide.get("free_species").with(imitation: {offset: 1})` is "Free Species Melody + Free Species With Imitation Harmony"; the equal guide from `Guide.get("free_species_with_imitation")` is "Free Species With Imitation"; adding `sequence: {}` to the first makes it "Free Species" again. This follows from settled decision 13, which allows it. No spec pins the first case.
6. **"`options` survives a JSON round trip" holds for the two Hashes.** With `bars: 8..12` beside them the Range comes back as `"8..12"`, as it did before this branch. The CHANGELOG sentence could say "each Hash".
7. **Nit.** The guard `chain_from(last).length > 1` at `reading.rb:56` and the memo that serves it are redundant by the reviewer's reading: without the guard the loop adds a chain of one statement, which is never admitted, and carries on from the same place. Not reproduced here.
8. **Examples that assert little.** `guide_eighteenth_century_inventions_spec.rb:140` and the tonal answer of No. 10 assert only that the three guidelines mark nothing, and would pass if the items were never added. Their presence is pinned in `eighteenth_century_harmony_spec.rb`.

### Not verified

- The pins were not read against the `.ly` fixtures again in this review, the new reading at upper 13:4:240 among them.
- The fuzzer figures of settled decision 9. The reviewer's own fuzz of 1,500 planted lines lost no planting against the merge base.

### Blocks `finish`

Nothing. No criterion fails, and no finding is a fault in what the story promises. Findings 1 to 4 are each a line or an example and worth doing before finishing; 5 and 6 are a pin and a word.

### After review (2026-12-01)

Each finding was checked again by a subagent of its own, and Rob chose the fix.

- Finding 1 fixed in `3152960d`: the unknown keys are tested with `empty?` and printed with `inspect`, so a `nil` key raises `ArgumentError` ending "and not nil", and an ordinary key reads `:answer` or `"length"`. A YAML file with a bare `null:` key gives such a Hash.
- Finding 2 was wrong as stated. The fourth rank key decides readings: two that keep every interval can differ in note values, and the key sets the one that matches in rhythm above the one that begins on a downbeat. It was unpinned. `bd675760` pins it with a constructed line and with two readings the finder already reported in Invention 8, bar 2 of the upper voice and bar 3 of the lower, read in the kern fixture.
- Finding 3 pinned in `393d8421`, with a figure stated three times and four times before it moves.
- Finding 4 fixed in `bc694130`: the comment says 26 and the example asserts `[26, 22, 7]`. Settled decision 9 is corrected in place.
- Finding 5 fixed in `3d0d48d3` (settled 18): a composite built by `with` is named from its members.
- Finding 6 reworded in `fd2b2403`, in the CHANGELOG and in the Downstream note.
- Finding 7 applied in `979e623f`: the guard and the memo are gone, with no reading changed over the inventions, the spec lines, and 2,000 fuzzed lines.
- Finding 8 was wider than stated: six of the eight examples passed against a guide holding none of the items. `da0a0da9` has them assert each item's fitness, and adds that No. 10 is discounted by name where a real answer is asked for.
- Nothing open from the review. Still not done: reading the Invention 1 pins against the `.ly` fixture again, and the fuzzer figures of settled decision 9.
- `rake validate` passes at `da0a0da9`.

## Learnings

- **A clause no spec fails without may still decide readings.** The second review called the finder's fourth rank key dead because 5,021 examples passed without it. A probe that compared readings with and without it found it deciding two readings in Invention 8 and 232 of 3,000 fuzzed lines. Before removing a finder clause, compare what the finder reports over the invention fixtures and a fuzz, not only whether the specs pass. Of the three clauses questioned this way, one was load-bearing and unpinned, one was unpinned, and one (the guard and its memo) was truly redundant.
- **Only Invention 1 has an exact list of its sequences.** Nos. 4, 8, and 10 pin chosen rows, so the finder reported two readings in No. 8 that nothing held in place. A change to ranking can move them without a failure.
- **A count kept in a comment needs an assertion beside it.** The corpus spec's two-note count went stale one commit after it was written, because its example asserted only "more than five", and the story's notes then carried the stale number and a baseline that did not reproduce.
- **"No fault from this guideline" passes when the guide does not hold the guideline.** Six examples over Bach's inventions passed against the unconfigured guide. Look up the item's fitness, which is nil when the item is missing.
- **A name taken from where a guide was configured gives equal guides different names.** It happened twice in this story, on `Configured` (settled 13) and on `CompositeGuide` (settled 18), and both times the fix was to name the guide from what it holds. Rob chose that over pinning the asymmetry each time.
- **A registered configuration must sit beside the guide it configures.** The corpus snapshot is compared in registry order, so appending the free species configurations at the end moved every row after them.
- **A sequence's match is the mean of its restatements, and a float pin must be written as the code computes it.** `(1 + 2 / 3.0) / 2` and `2.5 / 3` differ in the last bit.
- **Reviewing a second time with a reader who had not seen the first review found eight things the first had not**, and confirming each with a subagent of its own corrected two of them (finding 2 was wrong, findings 5 and 8 were wider than stated).
