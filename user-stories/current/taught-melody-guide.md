<!--
metadata:
  created_at:   2026-12-09T18:37:47-08:00
  activated_at: 2026-12-09T18:38:15-08:00
  planned_at:
  finished_at:
  updated_at:   2026-12-09T18:38:15-08:00
-->

# Story: Taught Melody Guide

Target release: 25.1.0

## Summary

AS a developer building melody lessons on head_music
I WANT a melody guide whose primary tier is the guidelines I choose, graded over `DiatonicMelody`'s rules as background
SO THAT a lesson can say what it teaches by configuring a guide, without subclassing one and reaching into the tier machinery

## Acceptance Criteria

### The guide

- A new configurable guide under `HeadMusic::Style::Guides` takes the guidelines a lesson teaches and grades them as the primary tier. Each entry is a guideline class or a configured item such as `MinimumNotes.with(8)`.
- `DiatonicMelody`'s gates are its gates, and `DiatonicMelody`'s primary items are its secondary tier.
- A guideline the lesson teaches is left out of the secondary tier, whatever its configuration there, so `MinimumNotes.with(8)` as a primary does not grade beside `DiatonicMelody`'s `MinimumNotes.with(5)`.
- An optional contour adds `Contoured.with(contour)` to the primaries and that contour's motion gate to the gates, as `ContourMelody` does today.
- A configuration that teaches nothing raises at `.with`, naming the guide.
- Two guides built from equal configurations are equal, including when the primaries arrive in a different container or the contour as a string.
- `ContourMelody` is expressed through the new guide, or the plan says why it stays separate. Either way the six `*_contour_melody` registry keys resolve as before, and any grade or mark that moves is listed and defended.
- The guide has a name and an instruction in `en`, and falls back to them in the other locales.

### Fixes the guide depends on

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

- **The name.** "Taught Melody" is a working title. The name should say that the caller chooses what is taught; `ContourMelody` is the special case where the one thing taught is a contour.
- **The background is `DiatonicMelody`, fixed.** Both existing callers need only that. A configurable background is new scope and waits for a caller that needs one.
- **How primaries are named.** The gem takes guideline classes and configured items. Whether it also offers a lookup from a snake_case key to a guideline class is open; Bard Theory keeps its own allowlist either way, since which rules a client may name is the app's decision.
- **Note bounds as options or as items.** Bard Theory passes `minimum_notes:` and `maximum_notes:` beside the guideline list. In the gem they can simply be primaries, `MinimumNotes.with(8)`, unless planning finds a reason for dedicated options.

### After the release

Bard Theory replaces the subclass with a plain factory that validates its configuration and calls the gem's `.with`. That is a Bard Theory story, written once 25.1.0 is out.

## Implementation Plan

[to be filled in by /stories plan]
