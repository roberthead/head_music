<!--
metadata:
  created_at:   2026-12-09T18:37:47-08:00
  activated_at: 2026-12-09T18:38:15-08:00
  planned_at:
  finished_at:
  updated_at:   2026-12-09T18:44:38-08:00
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
- An option `DiatonicMelody` does not take raises at `.with`, naming the guide and the option.
- `ContourMelody` is expressed through the configured `DiatonicMelody`, or the plan says why it stays separate. Either way the six `*_contour_melody` registry keys resolve as before, and any grade or mark that moves is listed and defended.
- A configured `DiatonicMelody` that matches no registry entry displays `DiatonicMelody`'s name and instruction. No new guide name or locale key is added.

### Fixes the configuration depends on

- **Same guideline, two settings.** A guide that holds one guideline at different configurations in its primary and secondary tiers raises when it is built, naming the guide and the guideline. A gate may still repeat a rubric guideline at another setting: `DiatonicMelody` gates on three notes and teaches five on purpose. No registered guide repeats a guideline across primary and secondary today.
- **Note bounds validated at configuration.** `MinimumNotes.with` and `MaximumNotes.with` raise `ArgumentError` for anything but a positive Integer. Today `"8"` is accepted and fails at assessment with a bare comparison error, and `0`, `-1` and `2.5` are accepted and graded.
- **Unconfigured guard in `Base`.** A guide class whose `items_by_tier` has required keywords raises from `assess` and `assess_items` with a message naming the guide and pointing at `.with`. `ContourMelody` loses its own copy of the guard, and its message keeps naming the registry key as an alternative.
- **Motion per contour.** The minimum melodic intervals each contour needs can be asked for directly, without reading the options of a registered `*_contour_melody` guide. The registry entries take their values from the same source.

### Housekeeping

- Nothing here is breaking against 25.0.0, or the plan names what is and why 25.1.0 can still carry it.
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

[to be filled in by /stories plan]
