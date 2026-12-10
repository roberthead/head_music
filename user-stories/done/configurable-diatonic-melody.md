<!--
metadata:
  created_at:   2026-12-09T18:37:47-08:00
  activated_at: 2026-12-09T18:38:15-08:00
  planned_at:   2026-12-09T18:52:12-08:00
  finished_at:  2026-12-10T12:10:04-08:00
  updated_at:   2026-12-10T12:10:04-08:00
-->

# Story: Configurable Diatonic Melody

Target release: 25.1.0

## Summary

AS a developer building melody lessons on head_music
I WANT to tell `DiatonicMelody` which guidelines a lesson teaches, and have its own rules drop to background
SO THAT a lesson can say what it teaches by configuring a guide, without subclassing one and reaching into the tier machinery

## Acceptance Criteria

### The configuration

- `DiatonicMelody.with(teaching: [...])` grades the named guidelines as the primary tier. Each entry is a guideline class or a configured item such as `MinimumNotes.with(8)`.
- Its gates are `DiatonicMelody`'s gates, and `DiatonicMelody`'s own primary items become the secondary tier.
- A guideline the lesson teaches is left out of the secondary tier, whatever its configuration there, so `MinimumNotes.with(8)` as a primary does not grade beside `DiatonicMelody`'s `MinimumNotes.with(5)`.
- An optional `contour:` adds `Contoured.with(contour)` to the primaries and that contour's motion gate to the gates, as `ContourMelody` does today.
- `DiatonicMelody` with no configuration grades exactly as it does in 25.0.0, and so does an empty `teaching:` with no contour.
- Two guides built from equal configurations are equal, including when the taught guidelines arrive in a different container or the contour as a string.
- An option a configurable guide does not take raises at `.with`, naming the guide and the option. This holds for every guide that takes options, not only `DiatonicMelody`.
- An entry in `teaching:` that is not a guideline raises `ArgumentError` at `.with`, naming the entry.
- `ContourMelody` is expressed through the configured `DiatonicMelody`, or the plan says why it stays separate. Either way the six `*_contour_melody` registry keys resolve as before, and any grade or mark that moves is listed and defended.
- A configured `DiatonicMelody` that matches no registry entry displays `DiatonicMelody`'s name and instruction. No new guide name or locale key is added.

### Fixes the configuration depends on

- **Same guideline, two settings.** A guide that holds one guideline at different configurations in its primary and secondary tiers raises when it is built, naming the guide and the guideline. A gate may still repeat a rubric guideline at another setting: `DiatonicMelody` gates on three notes and teaches five on purpose. No registered guide repeats a guideline across primary and secondary today.
- **Note bounds validated at configuration.** `MinimumNotes.with` and `MaximumNotes.with` raise `ArgumentError` for anything but a positive Integer. Today `"8"` is accepted and fails at assessment with a bare comparison error, and `0`, `-1` and `2.5` are accepted and graded.
- **Unconfigured guard in `Base`.** A guide class whose `items_by_tier` has required keywords raises from `assess` and `assess_items` with a message naming the guide and pointing at `.with`. `ContourMelody` loses its own copy of the guard, and its message keeps naming the registry key as an alternative.
- **Motion per contour.** The minimum melodic intervals each contour needs can be asked for directly, without reading the options of a registered `*_contour_melody` guide. The registry entries take their values from the same source.

### Housekeeping

- 25.1.0 carries the two tightened validations (note bounds, and one guideline at two settings). They are listed under Changed in plain wording and not marked **Breaking.** (decided 2026-12-09: neither input graded correctly before).
- Bard Theory's current `ExerciseRubricGuide` loads against this branch and grades its seeded rubrics the same as on 25.0.0.
- CHANGELOG entry under Unreleased.

## Notes

Recorded on 2026-12-09, the day 25.0.0 shipped.

### Where this comes from

Bard Theory holds the only subclass of a head_music class outside the gem: `ExerciseRubricGuide < HeadMusic::Style::Guides::SpeciesMelody`, in `app/services/exercise_rubric_guide.rb`. It builds a guide from a lesson's named guidelines, note bounds and target contour. To do that it overrides `items_by_tier`, calls `normalize`, reads `DiatonicMelody.gate_items` and `.primary_items`, and depends on the keyword arity of `items_by_tier` being what makes a guide configurable. A refactor of any of those in the gem breaks the app.

The class is two things. One is the mechanism this story moves into the gem. The other is app policy, which stays in Bard Theory:

- the allowlist of string keys a seed file or a client may name
- parsing of the `melody:` configuration hash, and the `target_contour` key
- the ranges a note bound may take (4..64 and 3..64) and the `InvalidRubric` error its controller rescues
- the word "exercise", which is Bard Theory's; in the gem the concept is a guide

### The fixes are workarounds in Bard Theory today

Each of the four fixes replaces code in `ExerciseRubricGuide` that exists because the gem does not do the job:

- it filters taught guidelines out of the secondary tier itself, because the duplicate check only catches identical configurations. Confirmed on 25.0.0: a guide builds with `MinimumNotes` at 3, 8 and 5 across gate, primary and secondary.
- it coerces and range-checks note bounds, because the gem accepts them unchecked
- its `assess` and `assess_items` overrides are marked "Copied from ContourMelody"
- it reads the motion gate through `Guide.get!("#{contour}_contour_melody").options[:minimum_melodic_intervals]`

### Decisions for planning

- **No new guide (decided 2026-12-09).** Guides are named for the kind of piece being written, and this is not a new kind of piece: the student writes the same diatonic melody and only the weighting changes. Every candidate name ("Taught Melody", "Focused Melody", "Melodic Study") described the rubric, not the music. So the feature is a configuration of `DiatonicMelody`, which also states the background in the call.
- **`.with` re-tiers here.** On other guides `.with` sets a parameter; `teaching:` moves `DiatonicMelody`'s own primaries to the secondary tier. Planning should check that the class-level readers (`primary_items`, `gate_items`) keep meaning the unconfigured guide, since `ContourMelody` and Bard Theory read them.
- **`ContourMelody` keeps its distance today.** Its comment says it is deliberately not a subclass of `DiatonicMelody` so that nothing is inherited by accident. Delegating to the configured guide is not inheritance, but planning should weigh that comment before rebuilding it.
- **Other backgrounds wait.** `teaching:` on any other guide is new scope, and waits for a caller that needs one.
- **How primaries are named.** The gem takes guideline classes and configured items. Whether it also offers a lookup from a snake_case key to a guideline class is open; Bard Theory keeps its own allowlist either way, since which rules a client may name is the app's decision.
- **Note bounds as options or as items.** Bard Theory passes `minimum_notes:` and `maximum_notes:` beside the guideline list. In the gem they can simply be primaries, `MinimumNotes.with(8)`, unless planning finds a reason for dedicated options.

### After the release

Bard Theory replaces the subclass with a plain factory that validates its configuration and calls `DiatonicMelody.with`. That is Bard Theory's backlog story `exercise-rubric-on-diatonic-melody`, blocked until 25.1.0 is out.

## Implementation Plan

### Approach

`DiatonicMelody` overrides `items_by_tier` with two optional keywords, as `FreeSpeciesMelody` does with `dotted_rhythms:`, so the bare class keeps its declared tiers and `.with` builds the re-tiered guide. The tiering itself is one public class method on `DiatonicMelody` that `ContourMelody` also calls. The four fixes land first, each in its own commit, because the configuration relies on them.

### What the probes found on 25.0.0

- `DiatonicMelody.with` returns a `Configured` with empty options. It is not equal to the class and has no key. `DiatonicMelody.with(teaching: [])` raises "takes no configuration".
- An unknown option on a guide that is configurable raises Ruby's bare `unknown keyword: :bogus`, naming no guide. Only a guide with no options at all gets the named message.
- A guide builds with one guideline at two settings inside the primary tier as well as across primary and secondary.
- `MinimumMelodicIntervals.with(0)` is accepted too: the bound lives on `MinimumThreshold`, which both minimum guidelines inherit.
- `ContourMelody.with(contour: :arch)` with no `minimum_melodic_intervals:` has no motion gate. The registry entries carry the count as an option.
- `GuideItem` equality is by guideline and configuration, so a guideline class and its wrapped item already compare equal once wrapped.

### Steps

1. **Capture a baseline before the first edit.** A scratch script outside the repo writes, for every registry entry, each tier's items (`inspect`) and the fitness of each corpus voice. Rerun and diff after steps 3, 6 and 7. The corpus spec pins grades; this also pins which items sit in which tier.

2. **Validate note bounds at configuration.** `lib/head_music/style/guidelines/minimum_threshold.rb` and `maximum_notes.rb`: `.with` raises `ArgumentError` unless the bound is a positive Integer, naming the guideline and the value. This covers `MinimumNotes`, `MinimumMelodicIntervals` and `MaximumNotes`. Every bound in `lib` is already a positive Integer.

3. **Reject one guideline at two settings in the rubric.** `lib/head_music/style/guides/base.rb`, beside `reject_duplicates` in `normalize`: across the primary and secondary tiers together a guideline may appear once. Gates are exempt. The message names the guide, the guideline and both configurations.

4. **Name the guide when an option is unknown, and guard unconfigured use in `Base`.**
   - `Base.with` compares the option names against the keywords of `items_by_tier`. A guide with no keywords keeps today's "takes no configuration" sentence, which `base_spec.rb` pins. A configurable guide gets "does not take: bogus", with the options it does take.
   - `Base.assess`, `assess_items`, `assess_flow` and `assess_flow_items` raise `ArgumentError` when `items_by_tier` has a required keyword. The message comes from an overridable `unconfigured_message` that names the guide and its required options.
   - `lib/head_music/style/guides/contour_melody.rb` drops its `assess` and `assess_items` overrides and keeps only its `unconfigured_message`, so the registry-key alternative stays in the sentence. `ContourMelody.guide_items` keeps raising `missing keyword: :contour`, which its spec pins.

5. **Say how much motion each contour needs.** `lib/head_music/style/guidelines/contoured.rb` gains `Contoured.minimum_melodic_intervals(contour)`: 2 for arch, valley and wave, 1 for ascending and descending, nil for static. `CONTOUR_CONFIGURATIONS` in `lib/head_music/style/guide.rb` takes its counts from it, keeping the key order and leaving the option off the static entry.

6. **Configure `DiatonicMelody`.** `lib/head_music/style/guides/diatonic_melody.rb`:
   - `.with(teaching: [], contour: nil)` canonicalizes before configuring: `teaching` as an Array of `GuideItem`, `contour` through `Contoured.normalized_contour`. An empty `teaching` and a nil `contour` are dropped from the options, so `DiatonicMelody.with` stays equal to what it returns today.
   - `.items_by_tier(teaching: [], contour: nil)` returns the declared tiers when both are absent. Otherwise the primaries are the taught items followed by `Contoured.with(contour)`, and the contour's motion gate joins the gates.
   - `.as_background(primary:, gate: [])`, the shared tiering: `DiatonicMelody`'s gates plus the extra gates, the given primaries, and `DiatonicMelody`'s primaries as secondary minus any guideline among the given primaries. The name is open to a better one.
   - An entry in `teaching:` that is not a guideline raises `ArgumentError` naming the entry.

7. **Build `ContourMelody` on `as_background`.** Its `items_by_tier` passes `Contoured.with(contour)` and its own optional motion gate. It stays a separate class with its own `minimum_melodic_intervals:` option, because the registry entries, the README and its specs all spell that configuration, and `Configured#guide_class` is public. Diff against the baseline: nothing should move.

8. **README and CHANGELOG.** A paragraph and example beside the contour passage in `README.md` (around line 177). `CHANGELOG.md` under Unreleased: the configuration under Added, the four fixes under Changed or Fixed, written from the captured diff.

9. **Check Bard Theory's current class against the branch.** A scratch script loads this branch's `lib`, requires Bard Theory's `app/services/exercise_rubric_guide.rb` (plain Ruby by design), builds the rubric of every seed file that has one, and grades a few melodies. Compare with the same script on `main`. Bard Theory's Gemfile says `~> 25.0`, so it will pick up 25.1.0 before its own story lands.

10. **Validate.** `bundle exec rake validate`, judged by exit status, then `bundle exec rake` for coverage. Check the RubyCritic grade of `base.rb`, `diatonic_melody.rb`, `contour_melody.rb`, `contoured.rb` and `guide.rb`.

### Data model changes

None. The serialization schema is untouched.

### Tests

- `spec/head_music/style/guidelines/minimum_notes_spec.rb`, `maximum_notes_spec.rb`, `minimum_melodic_intervals_spec.rb`: `.with` raises for `"8"`, `0`, `-1` and `2.5`, with no assess call in the example.
- `spec/head_music/style/guides/base_spec.rb`:
  - one guideline at two settings raises across primary and secondary and within primary, and does not raise between a gate and the rubric
  - no registered guide repeats a guideline in its rubric
  - an unknown option on a configurable guide names the guide and the option
  - a guide with a required keyword refuses `assess`, `assess_items` and the flow twins with the named message
- `spec/head_music/style/guidelines/contoured_spec.rb` and `spec/head_music/style/guide_spec.rb`: the six counts, and each registry entry's option equal to the count.
- `spec/head_music/style/guides/diatonic_melody_spec.rb`:
  - taught items are the primaries in the order given, the gates are unchanged, the secondary tier is the class's primaries minus the taught guidelines
  - `MinimumNotes.with(8)` taught leaves no `MinimumNotes` in the secondary tier
  - a contour adds `Contoured` last and the motion gate; static adds no gate
  - for each of the six contours, `DiatonicMelody.with(contour:)` holds the same items in the same tiers as the registered `*_contour_melody`
  - equal configurations are equal: class against wrapped item, symbol against string contour, `with` against `with(teaching: [])`
  - the class-level `primary_items` and `gate_items` are the same objects before and after a configured guide is built
  - an unknown option, an unknown contour, a non-guideline entry, a guideline taught twice, and a taught item identical to a gate each raise at `.with`, with no assess call
  - grading: a melody ending on the leading tone scores 1.0 unconfigured, is marked by `EndOnTonic` when that is taught, and scores 1.0 once it ends on the tonic
  - `display_name` and `instruction` are `DiatonicMelody`'s
- `spec/head_music/style/guides/contour_melody_spec.rb`: existing examples unchanged; the unconfigured examples now exercise the `Base` guard.
- Fail check for each new clause: delete it and confirm an example fails.

### What tightens against 25.0.0

Nothing that worked correctly stops working, but three inputs that were accepted now raise:

- a note or interval bound that is not a positive Integer. `"8"` already failed at assessment; `0`, `-1` and `2.5` were graded.
- a custom guide holding one guideline at two settings in its rubric, which was graded with both.
- an unknown option on a configurable guide still raises `ArgumentError`, with a different message.

Rob decided on 2026-12-09 that 25.1.0 carries the first two.

### Risks and open questions

- **Two spellings of a contour melody.** `DiatonicMelody.with(contour: :arch)` holds the same items as `Guide.get("arch_contour_melody")` but is a different guide: not equal to it, no key, displayed as "Diatonic Melody". Making the registry entries `DiatonicMelody` configurations would fix that and is breaking, because `ContourMelody.with(...)` is documented as equal to the registry entry. Left for a major release.
- **`normalize` names the wrong class.** A fault raised while `ContourMelody` builds through `as_background` says "DiatonicMelody declares …". Acceptable unless a spec pins the name.
- **Layering replaces.** `guide.with(teaching: [...])` on a configured guide replaces the taught list, as `Configured#with` merges options. Pinned in the spec so it is a decision.
- **RubyCritic.** `base.rb` gains two checks and sits in a file the score is sensitive to.
- **No key-to-guideline lookup.** The gem takes guideline classes only. The one caller spells its allowlist out as constants on purpose, so a renamed guideline fails at boot and a client key cannot reach an arbitrary constant; a lookup in the gem would serve nobody.

### What the build settled differently

- **Options are canonicalized through a hook.** `Base.with` checks the option names, then asks the guide's private `canonical_options`, then builds the `Configured`. `ContourMelody` and `DiatonicMelody` override the hook and no longer override `.with`. That is what lets `Base` name the guide for an unknown option on `ContourMelody` too, whose keyword signature used to raise first.
- **A missing required option raises at `.with`** with the guide's "requires configuration" sentence, where Ruby's "missing keyword" used to.
- **Tier validation moved to `Guides::Tiers`.** The two new checks took `base.rb` from 175 to 272 flog and RubyCritic graded it D, failing `rake validate`. `Tiers` now wraps and validates the declared entries, `Base.normalize` asks it, and `base.rb` is at 151, below where it started.
- **The duplicate-item message changed.** It said "in more than one tier", which is wrong for a lesson that names one guideline twice in a tier. It says "more than once".
- **A lone guideline is accepted for `teaching:`** without a list, and equals the one-item list.
- **`normalize` names `DiatonicMelody`** in a fault raised while `ContourMelody` builds. No spec pins the name there, and the plan accepted it.

### Verification

- Every registered guide holds the same items, in the same tiers, at the same strength as before the first edit (464 rows, diffed after steps 3 to 7 and after the extraction).
- The pinned corpus grades are unchanged: `guide_corpus_fitness_spec.rb` passes without regenerating the fixture.
- Bard Theory's `ExerciseRubricGuide`, loaded against `main` and against this branch, builds its four seeded rubrics and three more configurations to the same tiers, grades six melodies to the same fitness, and raises the same three errors.
- Each new clause was removed in turn and a spec failed: the bound check, the two-settings check, the unconfigured guard, the unknown-option check, the background filter, the dropping of empty options, the entry check, the motion gate, and the contour's place after the taught guidelines. The review found this untrue of the empty-list half of "the dropping of empty options", which no spec noticed; it is pinned now.
- `bundle exec rake validate` exits 0 (22,548 examples, RubyCritic 84.05, no file below C). `bundle exec rake` exits 0 with 99.80% line coverage.

## Review

Reviewed 2026-12-10 by an independent agent at `720666a4`; findings fixed through `14fcc6a5`.

### Acceptance criteria

| Criterion | Verdict | Note |
| --- | --- | --- |
| `with(teaching:)` grades the named guidelines as primary | ✅ | |
| Gates kept; the guide's primaries become secondary | ✅ | |
| A taught guideline is left out of secondary | ✅ | |
| `contour:` adds `Contoured` and the motion gate | ✅ | All six equal the registry tiers |
| Unconfigured and empty `teaching:` grade as 25.0.0 | ✅ | Registry dump and corpus grades identical |
| Equal configurations are equal | ✅ | Was partial: the converse failed (finding A), fixed |
| Unknown option names the guide, for every configurable guide | ✅ | Two edges (findings C, G), fixed |
| A non-guideline entry raises, naming it | ✅ | |
| `ContourMelody` through the shared tiering; six keys as before | ✅ | |
| Displays `DiatonicMelody`'s name and instruction; no new locale key | ✅ | |
| One guideline at two settings raises; gate exempt | ✅ | |
| Note bounds validated at configuration | ✅ | Was partial: a keyword passed around the check (finding B), fixed |
| Unconfigured guard in `Base` | ✅ | |
| Motion per contour from one source | ✅ | |
| Two tightened validations under Changed, not marked Breaking | ✅ | |
| Bard Theory's `ExerciseRubricGuide` loads and grades the same | ✅ | Rerun after the fixes: identical to `main` |
| CHANGELOG entry under Unreleased | ✅ | Was partial: one untrue sentence and unlisted changes (finding E), fixed |

### Findings

Each was reproduced before it was fixed.

- **A. Two lessons that grade differently compared equal.** `GuideItem` equality ignores strength on purpose, and this story is the first to put items in a configured guide's options. Teaching `EndOnTonic` at `:weak` equalled teaching it at full strength and shared its hash key, while one melody graded 0.882 under one and 0.921 under the other. `Configured` equality now reads its items' strengths.
- **B. A bound could be passed around the check.** `MinimumNotes.with(5, minimum: 0)` kept the zero; an item built with `GuideItem.new`, or wrapped from the bare class, was refused only at assessment. The guideline is now asked through `check_config` whenever an item is built on it, and `.with` takes the bound it was handed.
- **C. A guide whose `items_by_tier` takes `**options` could no longer be configured.** It could on 25.0.0. The name check stands aside for it.
- **D. `contour: false` escaped as a `NoMethodError`,** and the public `as_background` and `items_by_tier` validated nothing when called directly. Only `nil` means no contour, the tiering wraps what it is given, and `GuideItem` refuses anything that is not a guideline.
- **E. Prose that did not match the code.** The CHANGELOG claimed guides canonicalize in place of overriding `.with`, untrue of the harmony guides; two comments in `CompositeGuide` named a method that had moved; three comments in `base.rb` described behaviour the base no longer or never had. `Base.unconfigured_message` and `Guideline.positive_integer` had become public by accident and are private.
- **F. A spec passed with its behaviour removed.** Dropping the empty-list half of the clause that stores nothing for nothing asked left the suite green. Pinned, with a check that the spec fails without the clause. Also tightened: "requires a contour" now expects the sentence, the class readers are compared by identity, and a guide that overrides `.with` and calls `super` has a spec.
- **G. A string option key was reported as the option it resembles:** "does not take teaching. It takes: teaching, contour". Keys are shown as written.

### Checked and found sound

`Guides::Tiers` against the `normalize` it replaced; `Configured`, `CompositeGuide` and `ImitationAndSequence` for valid input; layering; a caller's array changed after configuring; the class-level readers after configured guides are built; the README example.

### Left as it is

- A harmony guideline is accepted in `teaching:` and graded against a solo voice. The gem does not police which guidelines suit which guide anywhere else.
- A Hash or nested list in `teaching:` is refused by naming the inner pair or list, not the whole argument.

### After the fixes

`bundle exec rake validate` exits 0 (22,571 examples, RubyCritic 84.04, no file below C). `bundle exec rake` exits 0 with 99.80% line coverage. Every registered guide still holds the items it held before the first edit.

## Learnings

- **A guide is named for the kind of piece, so a new way of using one is a configuration, not a class.** The story began as a `TaughtMelody` guide. Asking what the name described showed there was no new kind of piece, only `DiatonicMelody` with a lesson in front, and the feature became `DiatonicMelody.with(teaching:, contour:)`. `ContourMelody` then turned out to be one arrangement of the same tiering and now calls `as_background` too.
- **`lib/head_music/style/guides/base.rb` sits close to the RubyCritic D line.** It was at flog 174 before the story; four small validations took it to 272 and `rake validate` failed. Validation that concerns the tiers themselves now lives in `Guides::Tiers`. Check `base.rb`'s flog before adding to it, and put new tier rules in `Tiers`.
- **Validate where the object is built, not in the convenience method that usually builds it.** The bound check on `MinimumNotes.with` and the entry check in `DiatonicMelody.with` were each bypassed three ways: by keyword, by `GuideItem.new`, and by naming the bare class in a tier list. The checks that held were the ones in `GuideItem#initialize` (through `Guideline.check_config`) and `Tiers.wrap`.
- **A "no guideline twice" rule has to leave the gate out.** `DiatonicMelody` gates on three notes and a lesson may teach five, so the same guideline legitimately appears in the gate and in the taught tier at different settings. The rule covers primary and secondary only.
- **`GuideItem` equality ignores strength on purpose, so anything built from items must add strength back if it grades by it.** `Configured` compared equal for two lessons that graded 0.882 and 0.921. Its equality now includes the items' strengths.
- **An option-name check must stand aside for a guide whose `items_by_tier` takes `**options`.** The first version made such a guide impossible to configure, which 25.0.0 allowed.
- **The fresh reviewer earned its cost on a story I had already fail-checked.** I had removed each new clause and seen a spec fail, and still missed one half-clause (the empty-list side of an `||`), the strength equality, and the bypasses. Fail-check each operand of a compound condition, not the line.
- **Running Bard Theory's real `ExerciseRubricGuide` against `main` and the branch was the cheapest proof of compatibility.** A scratch script loading the app's class and its four seeded rubrics, diffed between the two, covered the downstream consumer without touching that repo.
- **Rob drives each phase with its own `/stories` command.** Answering the plan's open questions was not a request to implement. Stop at the end of a phase and say what the next command is.
- **Read the RuboCop "inspected" line, not the last line of output.** The output condenser replaces the tail, and two offenses were committed because the last line looked clean.
