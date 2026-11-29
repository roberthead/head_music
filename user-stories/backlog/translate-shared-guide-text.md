<!--
metadata:
  created_at:   2026-11-29T10:44:30-08:00
  activated_at:
  planned_at:
  finished_at:
  updated_at:   2026-11-29T10:52:00-08:00
-->

# Story: Translate Shared Guide Text

## Summary

AS a student using the gem's feedback in German, Spanish, French, Italian, or Russian
I WANT the gates and the background craft that every species guide shares in my language
SO THAT feedback on an exercise does not switch to English whenever it leaves the handful of rules the guide teaches

## Acceptance Criteria

- Names, instructions, and violations for the guidelines in the shared gate and craft lists (`MELODIC_GATES`, `HARMONIC_GATES`, `MOVING_MELODIC_CRAFT`, `INHERITED_HARMONIC_CRAFT`, and whatever else planning finds in the gate and secondary tiers of the registered guides) in de, es, fr, it, and ru
- The configured variants of those guidelines, including the `*_with_restruck_suspensions` strings of `always_move` and `consonant_downbeats`
- `AvoidOverlongSequences`, which the sequence story left in English because it is secondary
- Guide instructions for the guides that have none in the five locales (21 of 33 when this story was written)
- A display name (`guides.<key>.name`) for every registered guide in the five locales, so `display_name` no longer reads "Free Species" above a German instruction that calls the guide "freie Gattung"
- Russian plural forms (one, few, many) wherever a string pluralizes on a count, with the wording of each form pinned, not only its presence
- `guide_strings_spec.rb` fails on any missing key: the guard widens from the primary tier of `TAUGHT_LEAF_GUIDES` to the tiers this story covers
- CHANGELOG entry under Unreleased

## Notes

Recorded on 2026-11-29 after the free species stories. [free-species-translations](../done/free-species-translations.md) found that the premise "the other species guides were translated" did not hold: before it, each locale carried 33 style strings, all of them sentences naming a note value, kept there because `guide_strings_spec.rb` forbids a foreign note word in a translated sentence. Everything else fell back to English (through `en_GB` for de, fr, it, and ru; straight to `en` for es).

That story and the three after it translated only what each guide teaches: the guide's instruction and its primary tier, plus `BarCount`. The rule is enforced by `TAUGHT_LEAF_GUIDES` in `spec/head_music/style/guide_strings_spec.rb`. German now carries 102 of the 328 style strings. A student on a free species exercise reads German for "explain every dissonance" and English for "avoid crossing voices"; 30 of that guide's 34 items are in the second group.

### Why one story for the shared lists

The gates and secondary craft are shared across the species guides, so translating them once covers every guide at the same time. Translating guide by guide would repeat the same strings.

### Size

About 200 guideline keys in each of five locales. Planning should split the work by tier or guideline group so each part can be reviewed on its own.

### No native reader

No native speaker will review these translations (decided 2026-11-29). The translator is the authority: choose the term established in each language's counterpoint teaching, commit to it, and have a second pass check each sentence for meaning. The translations story's review found a German sentence that passed every spec and said the wrong thing.

### Carry over from the free species stories

- Translated templates use digits for counts. `Template.number_word` spells eight counts in feminine forms, which is wrong for a bar in German and Russian.
- A guide, its English strings, and its translations have to land in one commit, or the guard fails in between.
- Vocabulary already chosen in each locale file (see the glossary in the translations story's plan) should be reused.
- Vocabulary settled on 2026-11-29: the final of a mode is `Finalis` in German and `финалис` in Russian (`la finale`, `la finale`, `la final` elsewhere), not a gloss such as `Schlusston`; the double neighbor is `опевание` in Russian. Russian non-chord tones are `проходящий звук`, `вспомогательный звук`, `брошенный вспомогательный звук` (textbook usage), while the leading tone stays `вводный тон`. The coined "free species" terms (`freie Gattung`, `espèce libre`, `specie libera`, `especie libre`, `свободный разряд`) and the words for "texture" (`Satzweise`, `texture`, `scrittura`, `textura`, `фактура`) stand. Russian keeps `против cantus firmus`.

### Display names

No locale has a `guides.<key>.name`, so every guide's `display_name` is derived from its key and reads in English everywhere. The free species stories left the names alone on purpose: a picker with a few translated names among thirty English ones is worse than none. They belong here because they need the same vocabulary settled, including each locale's word for "species", for "guide" (`Leitfaden` and `руководство` are placeholders in one parenthesis so far), and the coined "free species" terms. Names show in pickers and headings, so planning may want them as the first part to ship.

## Implementation Plan

[to be filled in by /stories plan]
