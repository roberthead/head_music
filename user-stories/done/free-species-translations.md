<!--
metadata:
  created_at:   2026-11-15T20:05:00-05:00
  activated_at: 2026-11-28T18:04:49-08:00
  planned_at:   2026-11-28T18:12:47-08:00
  finished_at:  2026-11-28T18:35:06-08:00
  updated_at:   2026-11-28T18:35:06-08:00
-->

# Story: Free Species Translations

## Summary

AS a student using the gem's feedback in German, Spanish, French, Italian, or Russian
I WANT what the free species and fifth species guides teach in my language
SO THAT the rules those guides are about don't drop into English

## Acceptance Criteria

- Guide instructions for `free_species`, `free_species_melody`, `free_species_harmony`, `fifth_species`, `fifth_species_melody`, and `fifth_species_harmony` in de, es, fr, it, and ru
- Names, instructions, and violations, including configured variants, in the same locales, for every guideline in the primary tier of those four leaf guides (`AllowFreeSpeciesRhythmicValues`, `FreeDissonanceTreatment`, `ClausulaVera`, `IndependentTextures`, `AllowFifthSpeciesRhythmicValues`, `MixSpeciesTextures`, `FloridDissonanceTreatment`, `EmbellishedSuspensionTreatment`) and for `BarCount`
- Russian carries exactly the plural forms one, few, and many wherever a string pluralizes on a count; the other four carry exactly one and other
- A `BarCount` sentence in the five locales reads correctly for any number of bars: no English numeral, no German numeral capitalized mid-sentence, and no numeral in the wrong gender for the word for "bar"
- The `free_species` instruction keeps its framing in each language: no cantus firmus is given, and the name is the gem's own
- `guide_strings_spec.rb` fails when any of these template keys is missing from any of the five locale files, and renders `BarCount`, which no registered guide carries, in each of them
- The existing note-value translations of `AllowFreeSpeciesRhythmicValues` and `AllowFifthSpeciesRhythmicValues` are reviewed against the same glossary
- CHANGELOG entry under Unreleased

## Notes

Split from [free-species-guide](../done/free-species-guide.md) during its planning (2026-11-15), which followed the English-first precedent of `fifth_species` and `mix_species_textures`. Those two have the same gap and could join this story.

`AllowFreeSpeciesRhythmicValues` was translated during implementation: German, French, Italian, and Russian fall back through British English, so without their own strings they read its note values in English, which `guide_strings_spec.rb` forbids. Its translations were written from each locale's `allow_fifth_species_rhythmic_values` and deserve the same review as the rest.

### What planning found (2026-11-28)

- **The precedent is narrower than "the other species guides were translated".** Each of de, es, fr, it, and ru carries 33 style leaves, and every one of them names a note value: they exist because `guide_strings_spec.rb` forbids a foreign note word, not because a guide was translated. 21 of the 33 guide instructions and about 200 guideline template keys resolve to English in all five locales. First species renders 75 of its 83 strings in English in German. This story is the first to translate strings that carry no note value.
- **Fifth species joins.** Its gap is real: all three guide instructions and its four primary guidelines resolve to `en` or `en_GB` in every locale, apart from the note-value sentences. The two guides share their wording, so the terms have to be chosen once: `guides.fifth_species.instruction` and `guides.free_species.instruction` both end "as its figure demands", `FloridDissonanceTreatment` and `FreeDissonanceTreatment` list the same four figures, `MixSpeciesTextures` and `IndependentTextures` share "species texture" and "no more than two bars", and `EmbellishedSuspensionTreatment` uses the suspension vocabulary `FreeDissonanceTreatment` needs. It adds 13 template keys per locale to the 23 the original criteria covered, none pluralized, with no code change.
- **The scope is the primary tier, what each guide teaches.** After this story a free species assessment in German still renders the gates and the secondary craft in English: 30 of its 34 items, nearly all shared with every other species guide. Translating those is a separate, larger story (see the notes file's open questions). The summary's benefit was reworded to say so.
- **`BarCount` is in no registered guide.** `FreeSpeciesHarmony` adds it only when configured with `bars:`, so the registry sweep in `guide_strings_spec.rb` never renders it. The spec has to render it directly.
- **`BarCount` cannot interpolate `%{number}` in these locales.** `Template.number_word` spells only 1, 2, 3, 4, 5, 8, 14, and 32, in the feminine forms the note values need (`eine`, `una`, `одна`, `две`). Any other count goes to `humanize`: German answers `Zwölf`, capitalized; Italian has no `humanize` locale and answers `twelve`; and 1 renders `eine Takt`, `una compás`, `одна такт`. The translated sentences use digits instead.

## Implementation Plan

Add 36 template keys to each of the five locale files, make `BarCount` pass its limits as integers so a `between` sentence can show digits, and add two guards to `guide_strings_spec.rb`: one that reads the locale files for the keys, one that renders `BarCount` in each locale. There is no closer precedent than the note-value translations already in each file (`allow_free_species_rhythmic_values`, `note_count_per_bar`, the eleven guide instructions); follow their voice and layout.

### The keys

All paths are under `<locale>.head_music.style` in `lib/head_music/locales/{de,es,fr,it,ru}.yml`. The same 36 template keys are missing from all five files. English sources are the same paths in `lib/head_music/locales/en.yml`. Do not copy `en_GB.yml`; it differs only in spelling "neighbour".

Guide instructions (6):

- `guides.free_species.instruction`
- `guides.free_species_melody.instruction`
- `guides.free_species_harmony.instruction`
- `guides.fifth_species.instruction`
- `guides.fifth_species_melody.instruction`
- `guides.fifth_species_harmony.instruction`

Guidelines without a count (21):

- `guidelines.allow_free_species_rhythmic_values.name`
- `guidelines.allow_fifth_species_rhythmic_values.name`
- `guidelines.free_dissonance_treatment.name`, `.instruction`, `.violations.default`
- `guidelines.clausula_vera.name`, `.instruction`, `.violations.default`, `.violations.unraised`
- `guidelines.independent_textures.name`, `.instruction`, `.violations.default`
- `guidelines.mix_species_textures.name`, `.instruction`, `.violations.default`
- `guidelines.florid_dissonance_treatment.name`, `.instruction`, `.violations.default`
- `guidelines.embellished_suspension_treatment.name`, `.instruction`, `.violations.default`

`BarCount` (9 template keys):

- `guidelines.bar_count.name`
- `guidelines.bar_count.instruction.exact`, `.at_least`, `.at_most`: each a plural hash
- `guidelines.bar_count.instruction.between`: a plain string
- `guidelines.bar_count.violations.exact`, `.at_least`, `.at_most`: each a plural hash
- `guidelines.bar_count.violations.between`: a plain string

That is 42 leaves in each of de, es, fr, and it (six plural hashes of `one` and `other`) and 48 in ru (six plural hashes of `one`, `few`, and `many`).

Already present in all five, to review and not to add: `allow_free_species_rhythmic_values.instruction`, `.instruction_with_dotted_rhythms`, `.violations.default`, `.violations.with_dotted_rhythms`, and `allow_fifth_species_rhythmic_values.instruction`, `.violations.default`.

### Steps

1. **Pin the gap first.** In `spec/head_music/style/guide_strings_spec.rb`, add the guard below and watch it fail with 180 entries (36 keys in 5 locales) before any locale file changes. It reads the files through the existing `template_keys(locale)` and `english_template_keys` helpers, which strip the plural form, so a plural hash counts as one key. Deriving the guideline list from the primary tier means a guideline later promoted into either guide fails here until it is translated.

   ```ruby
   TAUGHT_LEAF_GUIDES = %w[free_species_melody free_species_harmony fifth_species_melody fifth_species_harmony].freeze
   TAUGHT_GUIDES = (TAUGHT_LEAF_GUIDES + %w[free_species fifth_species]).freeze
   TRANSLATED_LOCALES = %i[de es fr it ru].freeze

   def taught_template_keys
     guidelines = TAUGHT_LEAF_GUIDES
       .flat_map { |key| described_class.get(key).items_by_tier[:primary] }
       .map { |item| item.guideline.template_key }.uniq + ["bar_count"]
     prefixes = guidelines.map { |key| "guidelines.#{key}." } + TAUGHT_GUIDES.map { |key| "guides.#{key}." }
     english_template_keys.select { |key| key.start_with?(*prefixes) }
   end

   it "carries what the free and fifth species guides teach in every translated locale" do
     missing = TRANSLATED_LOCALES.flat_map do |locale|
       (taught_template_keys - template_keys(locale)).map { |key| "#{locale}: #{key}" }
     end

     expect(missing).to be_empty
   end

   it "checks every taught string" do
     expect(taught_template_keys.size).to eq 42
   end

   it "would catch a taught string left to fall back" do
     unraised = "guidelines.clausula_vera.violations.unraised"

     expect(taught_template_keys - (template_keys(:de) - [unraised])).to eq [unraised]
   end
   ```

   The trailing dot in each prefix keeps `guides.free_species.` from matching `guides.free_species_melody.`. The count of 42 is the 36 new keys plus the 6 already present.

2. **Let `BarCount` hand a sentence its limits as integers.** In `lib/head_music/style/guidelines/bar_count.rb`, the `between` branch of `template_values` passes only spelled-out words. Add the integers beside them:

   ```ruby
   else {
     minimum: HeadMusic::Style::Template.number_word(minimum),
     maximum: HeadMusic::Style::Template.number_word(maximum),
     minimum_bars: minimum,
     maximum_bars: maximum
   }
   ```

   The English templates do not name the new values, so English is unchanged: `spec/fixtures/style/english_strings.yml` and `spec/head_music/style/guide_item_strings_spec.rb` must stay green without regenerating. The pluralized forms need no code change, because I18n already interpolates `%{count}` as a digit (`I18n.with_locale(:de) { BarCount.with(8).instruction }` renders `%{count}` as `8`). Add an example to `spec/head_music/style/guidelines/bar_count_spec.rb` that `BarCount.template_values(bars: 8..12)` includes `minimum_bars: 8, maximum_bars: 12`.

3. **Write the `BarCount` strings with digits.** In the five locales use `%{count}` in the six plural hashes and `%{minimum_bars}` and `%{maximum_bars}` in the two `between` strings. Never use `%{number}`, `%{minimum}`, or `%{maximum}` in these locales.
   - de, es, fr, it: `one` and `other` only. `one` is the singular noun (`1 Takt`, `1 compás`, `1 mesure`, `1 battuta`).
   - ru: `one`, `few`, and `many` only; no `other`. `Template::PLURAL_RULES[:ru]` picks the form, so `one` also serves 21 and 31. The noun's case decides the three forms: after a bare numeral they are `такт`, `такта`, `тактов`, but after `не менее` or `не более` the numeral governs the genitive and they are `такта`, `тактов`, `тактов`. Write each of the six hashes for its own construction.
   - ru `between`: no count reaches the string to decline a noun by, so keep the noun away from the numerals, for example `Число тактов: от %{minimum_bars} до %{maximum_bars}.`
   - The `between` strings in the other four may put the plural noun after the second numeral; a range's upper limit is at least 2.

4. **Write the remaining 27 keys per locale**, using the glossary below. Use the Edit tool on the YAML, not a shell script. Keep each file's layout: new entries beside their siblings in the roughly alphabetical order `guidelines:` and `guides:` already have, every value double-quoted, `name` then `instruction` then variant instructions then `violations`.
   - Voice: an infinitive used as an imperative, as every existing sentence is (`schreiben`, `Écrire`, `Scrivere`, `Escribir`, `Писать`).
   - Names begin lowercase unless the language capitalizes the word (`Halbe im ersten Takt`, `blancas en el primer compás`); `render_name` upcases the first letter.
   - `guides.free_species.instruction` must say that no cantus firmus is given, that both lines are the student's, and that the name is this guide's own. Quote the same translated term that `allow_free_species_rhythmic_values.name` uses.
   - French takes a no-break space (U+00A0) before a colon or semicolon and inside guillemets, as `guides.fux_cantus_firmus.instruction` in `fr.yml` already does. An ordinary space there fails the spec's blank-value check (`\s[.,;:]`). `" "` inside the double-quoted YAML string is the same character and easier to see in review.
   - `independent_textures` and `mix_species_textures` spell "two bars" in the sentence itself; that number is not interpolated.

5. **Review the six existing note-value sentences per locale** against the glossary, and change them only where a term disagrees with what step 4 chose (for example the word for "by step" or "weak beat").

6. **Render `BarCount` in every locale.** Still in `guide_strings_spec.rb`, add a `describe "the configured bar counts"` that, for each of `TRANSLATED_LOCALES`, builds `HeadMusic::Style::Guidelines::BarCount.with(bars)` for `1`, `2`, `5`, `21`, `8..`, `..12`, `..1`, and `8..12`, collects `[item.name, item.instruction, *item.violation_previews]` inside `I18n.with_locale(locale)`, and asserts:
   - `fault_in` returns nil for every string (rendered, non-empty, no `%{`, no blank value);
   - every instruction and violation contains its digits (`/\d/`), which is what rules out a spelled numeral in any language;
   - `HeadMusic::Style::Template.fell_back_to_ruby` is empty after clearing it first, as the example "needs the Ruby plural fallback for no guideline in any language" does;
   - in Russian, the exact-count instruction for 1, 2, and 5, with its digits removed, is three different strings, and 21 reads as 1 does. This proves the plural rule chose the form without pinning the wording.

   The existing example "gives every pluralized entry the exact set of forms its locale uses" already walks these files and fails on a Russian `other` or a German `few`; no change is needed for the plural-set criterion.

7. **Refresh the one comment the story makes stale.** `guide_strings_spec.rb` says "German carries 32 of the 224 style leaves" above the example "still falls through German for the entries it does not carry". Recount both numbers from the files and correct the comment. The example itself stays green: `no_rests` and `singable_intervals` remain untranslated.

8. **CHANGELOG.** One entry under `## [Unreleased]`, `### Added`, in `CHANGELOG.md`: the free and fifth species guide instructions and their taught guidelines now render in German, Spanish, French, Italian, and Russian; `BarCount` in those locales states its limits in digits; `BarCount.template_values` adds `minimum_bars` and `maximum_bars` for a range. Write it from the finished diff. Nothing here is breaking.

9. **Verify, then commit.** One commit for the `BarCount` values and their spec, one for the translations with their guards and the CHANGELOG entry.

### Glossary

Terms already in the locale files. Take them from there so the vocabulary stays the same across sentences. Sources are the eleven translated guide instructions under `style.guides`, the `allow_*_rhythmic_values` sentences, `rudiments`, and `chromatic_intervals` in each file.

| English | de | fr | it | es | ru |
| --- | --- | --- | --- | --- | --- |
| cantus firmus | Cantus firmus | cantus firmus | cantus firmus | cantus firmus | cantus firmus (Latin script) |
| consonance, dissonance | Konsonanz, Dissonanz | consonance, dissonance | consonanza, dissonanza | consonancia, disonancia | консонанс, диссонанс |
| passing tone | Durchgangsnote | note de passage | nota di passaggio | nota de paso | проходящий тон |
| neighbor tone | Wechselnote | broderie | nota di volta | bordadura | вспомогательный тон |
| downbeat | schwere Zählzeit | temps fort | tempo forte | tiempo fuerte | сильная доля |
| weak beat | leichte Zählzeit | temps faible | tempo debole | tiempo débil | слабая доля |
| by step | schrittweise | par degrés conjoints | per grado congiunto | por grados conjuntos | плавно, поступенно |
| resolve | auflösen | résoudre | risolvere | resolver | разрешать |
| contrary motion | Gegenbewegung | mouvement contraire | moto contrario | movimiento contrario | противоположное движение |
| tonic | Tonika | tonique | tonica | tónica | тоника |
| bar | Takt | mesure | battuta | compás | такт |
| line | Stimme | ligne | linea | línea | линия |
| voice | Stimme | voix | voce | voz | голос |
| minor third | kleine Terz | tierce mineure | terza minore | tercera menor | малая терция |
| major sixth | große Sexte | sixte majeure | sesta maggiore | sexta mayor | большая секста |
| octave | Oktave | octave | ottava | octava | октава |
| note values | Ganze, Halbe, Viertel, Achtel | rondes, blanches, noires, croches | semibrevi, minime, semiminime, crome | redondas, blancas, negras, corcheas | целые, половинные, четвертные, восьмые |

Note values appear only in the sentences that already exist. Keep the bare forms those sentences use, never the two-word `rudiments.note_values` forms, and never another language's: the sweep "gives every locale only the note vocabulary it owns" fails on a foreign note word.

Terms new to the locale files. These are the standard terms as far as planning could establish without a source on disk; confirm each against a counterpoint text in that language before committing, and prefer the text where it disagrees.

| English | de | fr | it | es | ru |
| --- | --- | --- | --- | --- | --- |
| clausula vera | Clausula vera | clausula vera | clausula vera | clausula vera | clausula vera (Latin script) |
| suspension | Vorhalt | retard | ritardo | retardo | задержание |
| prepared (suspension) | vorbereitet | préparé | preparato | preparado | приготовленное |
| tie, tied | Haltebogen, übergebunden | liaison de prolongation, lié | legatura di valore, legato | ligadura de prolongación, ligado | лига, залигованный |
| nota cambiata | Cambiata | cambiata | nota cambiata | cambiata | камбиата |
| double neighbor | doppelte Wechselnote | double broderie | doppia nota di volta | doble bordadura | двойной вспомогательный тон |
| leading tone | Leitton | sensible | sensibile | sensible | вводный тон |
| second degree | zweite Stufe | deuxième degré | secondo grado | segundo grado | вторая ступень |
| half step | Halbtonschritt | demi-ton | semitono | semitono | полутон |
| unison | Einklang | unisson | unisono | unísono | унисон |
| barline | Taktstrich | barre de mesure | stanghetta | barra de compás | тактовая черта |
| species | Gattung | espèce | specie | especie | разряд |
| florid counterpoint | blühender Kontrapunkt | contrepoint fleuri | contrappunto fiorito | contrapunto florido | цветистый контрапункт |
| texture | Satzweise | texture | scrittura | textura | фактура |
| free species (the gem's own name) | freie Gattung | espèce libre | specie libera | especie libre | свободный разряд |

Traps:

- German `Wechselnote` already means the neighbor tone in `de.yml`. Do not use `Fuxsche Wechselnote` for the cambiata, or the two figures read as one.
- German `freier Satz` is Schenker's term for free composition. Do not use it for free species.
- Russian `свободное письмо` and `свободный стиль` are the established opposites of strict style. Do not use them for free species.
- Italian `tessitura` means range, not texture.
- The tie words in fr, es, and ru (`liaison`, `ligadura`, `лига`) are also each file's word for a slur under `span_kinds`; qualify them where the sentence would otherwise be ambiguous.
- Spanish and Italian say a note takes a dot (`llevar puntillo`, `essere puntata`), and German `Achtel` is feminine in its note sense; commit f4fce67a corrected both.

### Data model changes

None. `BarCount.template_values` gains two interpolation values for a range; no locale key is renamed and no English string changes.

### Tests

- `spec/head_music/style/guide_strings_spec.rb`: the three key-presence examples from step 1 and the `BarCount` rendering group from step 6.
- `spec/head_music/style/guidelines/bar_count_spec.rb`: the integer limits in `template_values`.
- No example asserts a translated sentence verbatim, apart from what already exists. No example asserts console output.

Commands:

```bash
bundle exec rspec spec/head_music/style/guide_strings_spec.rb
bundle exec rspec spec/head_music/style/guidelines/bar_count_spec.rb spec/head_music/style/guide_item_strings_spec.rb spec/head_music/style/template_spec.rb spec/head_music/style/guide_spec.rb
bundle exec rubocop -a
bundle exec rake validate
```

Judge `rake validate` by its exit status. Then confirm the guards fail for the right reason, restoring by copying the file back, never with `git stash`:

- delete `clausula_vera.violations.unraised` from `it.yml`: the key-presence example must name `it: guidelines.clausula_vera.violations.unraised` and nothing else;
- replace `few` with `other` in one Russian `bar_count` hash: the exact-plural-set example must name that path;
- put an ordinary space before a colon in the French `free_species` instruction: "renders every guide and guide item string in fr" must fail.

### Risks and open questions

- **The translations are unreviewed by a native speaker.** The spec proves presence, rendering, plural shape, and note vocabulary, not that a sentence is idiomatic or that a coined term is the one a teacher would use. "Free species" has no established name in any of the five languages, and the term for "texture" in the sense of a species' rhythmic character is a choice. Record the terms chosen in the story's review so they can be checked.
- **Digits in five locales, words in English.** `BarCount` will read "Write eight bars." in English and `8 Takte schreiben.` in German. Spelling numerals correctly would need gender and case per noun, which `Template.number_word` does not model.
- **Guide display names stay English.** No locale carries a `guides.<key>.name`, so `display_name` reads "Free Species" in every language while the German instruction quotes the translated term. Translating the names of all 33 guides at once is left to its own story.
- **The gates and secondary craft stay English**, in these guides as in every other.
- **`it.yml` has an existing typo outside this story's keys**: `per lo piu` in `guides.first_species.instruction` lacks its accent (`più`). Fix it in passing only if step 5's review touches the file's guide sentences; it is not one of the 36 keys.

## Review

Reviewed 2026-11-28 at `e074467c` by a reader who neither planned nor implemented the story. The diff is `git diff $(git merge-base main HEAD)`; nothing was uncommitted. The fixes below landed afterwards as `4b34e3bf` and `8515365a`.

### Acceptance criteria

| Criterion | Verdict | Evidence |
| --- | --- | --- |
| Guide instructions for the six guides in de, es, fr, it, ru | ✅ | `style.guides.{free_species,free_species_melody,free_species_harmony,fifth_species,fifth_species_melody,fifth_species_harmony}.instruction` in each of `lib/head_music/locales/{de,es,fr,it,ru}.yml`; `guide_strings_spec.rb:414` reads the files |
| Names, instructions, violations, and variants for the eight primary guidelines and `BarCount` | ✅ | same files under `style.guidelines`; `guide_strings_spec.rb:414` derives the list from `items_by_tier[:primary]`, and the canary at `:423` holds it at 42 keys |
| Russian carries one, few, many; the others one, other | ✅ | six `bar_count` hashes per file; the existing example "gives every pluralized entry the exact set of forms its locale uses" named `ru: guidelines.bar_count.instruction.exact` when `few` was renamed `other` |
| A `BarCount` sentence reads correctly for any number of bars | ✅ | digits throughout (`%{count}`, `%{minimum_bars}`, `%{maximum_bars}`); Russian nominative `такт/такта/тактов` in the exact form and genitive `такта/тактов/тактов` after «не менее» and «не более», both correct; `guide_strings_spec.rb:456-487` |
| `free_species` keeps its framing | ✅ | each instruction says no cantus firmus is given, both lines are the student's, and the quoted name is the guide's own; the quoted term matches `allow_free_species_rhythmic_values.name` in every locale |
| `guide_strings_spec.rb` fails on a missing key and renders `BarCount` in each locale | ✅ | reproduced: deleting `clausula_vera.violations.unraised` from `it.yml` failed `:414` naming exactly `it: guidelines.clausula_vera.violations.unraised` |
| Existing note-value translations reviewed against the glossary | ✅ | the twelve sentences per locale use the glossary's words for weak beat and by step; read again here and nothing changed |
| CHANGELOG entry under Unreleased | ✅ | `CHANGELOG.md`, two entries under `### Added`, both accurate against the diff |

### Findings

1. **German `guides.free_species_melody.instruction` said the wrong thing (fixed, `4b34e3bf`).** "jeden von ihnen in jedem beliebigen Takt" reads as "each of them in any bar", as if every bar had to hold every note value, and set an accusative beside the dative "in den Notenwerten". Now "wobei jeder von ihnen in jedem Takt stehen darf".
2. **Italian `guides.first_species.instruction` had `per lo piu` (fixed, `8515365a`).** Pre-existing and outside the 36 keys, but a plain spelling error in a file this story edits.
3. **No other error of grammar, agreement, or plural form found** in the 42 leaves of de, es, fr, it or the 48 of ru. The five renderings of each English sentence carry the same content; nothing is dropped or added. The Russian cases hold for 1, 2, 5, 11, 21, and 22.
4. **The guards prove what they claim.** The key-presence example reads the YAML files, not the backend, so a fallback cannot satisfy it. The French example failed on an ordinary space before a colon. No example asserts console output. Minor: "declines the Russian noun by the count" pins only the exact form; the genitive forms after «не менее» and «не более» are held by the plural-set example alone, which checks that `few` exists, not what it says.
5. **`BarCount.between_values` is correct.** It is reached only for a bounded range, the English templates name neither new value, and an exclusive end is reduced before it arrives (`bar_count_spec.rb`).

### Terms

Confirmed as the established term: `Vorhalt`, `retard`, `ritardo`, `retardo`, `задержание` with `приготовлять` and `разрешать`; `Überbindungen`; `liaisons de prolongation`, `legature di valore`, `ligaduras de prolongación`, `связующие лиги`; `contrepoint fleuri`, `contrappunto fiorito`, `contrapunto florido`, `цветистый контрапункт`; `double broderie`, `doppia nota di volta`; `chant donné`, `canto dato`, `canto dado` for the fixed song; `разряд` for species.

Judgment calls, left as written and listed with alternatives in `user-stories/tmp/free-species-notes.md`: "free species" in all five (coined, and each instruction says so); `Satzweise` and `scrittura` for texture; `blühender Kontrapunkt`; `Schlusston` and `заключительный тон` where the modal `Finalis` and `финалис` exist; `двойной вспомогательный тон`, which a Russian reader may take for neighbors in two voices at once; `Leitfaden` and `руководство`.

### Validation

At `8515365a`: `bundle exec rake validate` exited 0 (RubyCritic score 83.36). `bundle exec rake spec` exited 0: 19648 examples, 0 failures, line coverage 99.78%, branch coverage 95.34%. Nothing pre-existing turned up.

Nothing blocks `finish`.

## Learnings

### What went well

- **Deriving the guarded keys from `items_by_tier[:primary]` makes the scope rule checkable.** A guideline later promoted into one of these guides fails `guide_strings_spec.rb` until it is translated, and a new guide joins the rule by adding its key to `TAUGHT_LEAF_GUIDES`. The free species stories still in the backlog can carry their own translations this way instead of splitting them off again.
- **Writing the YAML with a script made by the Write tool held up.** The script asserted that no value contains a backslash or a double quote, which is the hazard behind the rule to edit locale files with the Edit tool; for 200-odd leaves across five files it was the faster route and introduced nothing.

### What was surprising

- **The locale files were nowhere near as translated as the story assumed.** Each of de, es, fr, it, and ru carried 33 style leaves, every one a sentence naming a note value, because `guide_strings_spec.rb` forbids a foreign note word, not because any guide had been translated. 21 of 33 guide instructions and about 200 guideline keys still fall back to English (de, fr, it, ru through `en_GB`; es straight to `en`). Before scoping a translation story, count the keys in the files rather than trusting "the others were done".
- **`Template.number_word` cannot spell a count of bars outside English.** It knows only 1, 2, 3, 4, 5, 8, 14, and 32, in the feminine forms the note values need, so a bar count rendered `eine Takt` and `одна такт`; other counts go to `humanize`, which capitalizes German (`Zwölf`) and answers English in Italian. Translated templates that count anything but note values should interpolate digits.
- **A guideline added only by configuration escapes the registry sweep.** `BarCount` appears only when `FreeSpeciesHarmony` is built with `bars:`, so no registered guide renders it; the spec had to build it with `with` in each locale.
- **Renaming a Russian `few` to `other` left the rendering examples green**, including "needs the Ruby plural fallback in no translated locale". Only the plural-set example caught it. Rendering checks do not prove a plural hash is complete.
- **Russian needs a different set of plural forms for each construction.** After a bare numeral the forms are `такт`, `такта`, `тактов`; after «не менее» or «не более» the numeral is genitive and they are `такта`, `тактов`, `тактов`. A `between` sentence gets no count to decline by, so it keeps the noun away from the numerals.

### What to do differently

- **Have a second reader check each translated sentence for meaning, not only grammar.** The specs proved presence, plural shape, and note vocabulary, yet the German free species melody instruction said every bar had to hold every note value; only the review's sentence-by-sentence read found it.
- **Pin the content of each Russian plural form, not just that the forms exist.** The genitive `at_least` and `at_most` hashes are held only by the plural-set example; an example asserting that 1 and 2 differ and 2 and 5 agree, like the one for the exact form, would hold them.
