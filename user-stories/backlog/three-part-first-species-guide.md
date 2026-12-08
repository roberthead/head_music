<!--
metadata:
  created_at:   2026-12-07T17:54:29-08:00
  activated_at:
  planned_at:
  finished_at:
  updated_at:   2026-12-07T17:54:29-08:00
-->

# Story: Three-Part First Species Guide

## Summary

AS a counterpoint student writing two voices against a cantus firmus
I WANT a guide that grades three-part first species by the rules Salzer and Schachter teach
SO THAT my exercises are judged as three-voice chords, not as two duets that each happen to include the cantus

## Acceptance Criteria

- A registered guide grades each added voice of a three-voice first-species flow, with the cantus in the lowest, middle, or highest voice. The cantus voice is never graded.
- **Consonance is judged against the bass.** Each chord must be a major or minor triad in ⁵₃ or ⁶₃ position, a diminished ⁶₃, or an incomplete chord. A fourth between the upper voices draws no mark when the bass supports it (pp. 27, 29), and neither does a tritone between the upper voices of a diminished ⁶₃ (p. 27). The guide marks the root-position diminished triad, the augmented triad and its ⁶₃, the ⁶₄, and any chord that is not a triad, such as Example 1-59 (pp. 27–28).
- **Incomplete chords.** A tripled tone is marked anywhere but the first or last bar. A doubled fifth outside those bars is marked more lightly than a tripled tone, because the book allows it "very occasionally". A doubled sixth is marked in the first or last bar. More than two incomplete chords in a row are marked (pp. 28–29).
- **Unisons and doubling.** A unison is marked anywhere but the first or last bar, and in those bars it may only double the tonic. A doubled leading tone is marked anywhere. An incomplete chord in the first or last bar must double the tonic (pp. 29–30).
- **Spacing.** Outside the first and last bars, outer voices less than a fifth apart are marked. Outer voices more than two octaves apart are marked except at a climax, and upper voices more than an octave apart are marked more lightly (p. 30).
- **Outer voices.** They are held to the two-part rules: perfect and imperfect consonances in balance, with imperfect ones predominating, and no more than three consecutive intervals of the same kind between any two voices. Examples 1-72 (too many tenths) and 1-73 (too many perfect intervals) each draw the mark the text gives them (pp. 31–32).
- **Motion.** Parallel and antiparallel perfect consonances are marked between any two voices. Similar motion into a perfect consonance between the outer voices is marked as in two-part writing. Between an inner and an outer voice it draws no mark when two things hold: the other outer voice moves in contrary direction, and, if the pair is top and middle, the top voice moves by step. The guide pins Examples 1-74 and 1-75 (p. 32).
- **Beginning.** The first chord has the tonic in the lowest voice and doubles no tone but the tonic. The top voice may begin on the third (pp. 32–33, Example 1-77).
- **Cadence.** The penultimate chord is complete and consonant (a diminished ⁶₃ counts as consonant) and holds the second degree and the leading tone, raised in minor. Each of those two steps to the tonic. The forms in Examples 1-78 to 1-80 draw no mark, including the bass leaping a fourth or fifth to the tonic and the similar motion into the final octave (pp. 33–34).
- **Cross relation.** In minor, a natural seventh in the bar before the raised seventh is marked, whether it sits in the same voice or in another (p. 34).
- **Added voices are judged as three-part lines.** The melodic guide's ruleset is the one stated for the three-part case:
  - An inner voice may end on the third or fifth.
  - The lowest voice may reach the final by a leap of a fourth or fifth.
  - The top voice may begin on the third.
  - A tied repeat, which the book allows twice in an exercise (p. 19), is one note held, not a rhythm fault.
- **The book's exercises are a fixture,** following the precedent of `SALZER_SCHACHTER_FIFTH_SPECIES_EXAMPLES` in `spec/spec_helper.rb`.
  - Examples 1-83 and 1-84a–d draw no mark for any rule the text states. Each mark that remains is named in the spec, along with the reason it stays.
  - Example 1-82 draws the faults the text names: the static opening of tied pairs, the repeated A in the bass, and the incomplete chord in bar 4.
  - Example 1-63a draws its tripled tone in a middle bar, and 1-63b draws none.

## Notes

### What the guides do today

Each finding below was probed on 2026-12-07 against `main` at `f84c3627`, using the ABC transcription described under Sources.

- **`first_species` fails the book's own three-part exercises.** Graded voice by voice against the cantus, 1-73, 1-82, 1-83, and 1-84a–d score 0.69 to 1.0. Of their 14 added voices, only the top voice of 1-84c is adherent. The marks come from treating each voice as a two-part counterpoint:
  - Every tied repeat breaks "one whole note in each middle bar" and `OneToOne`.
  - A fourth between the cantus and an upper voice is marked as a dissonant downbeat, as in 1-82 bar 2, where G4 sits over D4.
  - Inner voices are marked for not ending on the tonic.
  - The bass's leap to the final, in 1-84a, b, and d, is marked under "step up to the final note".
  - The descending minor sixth in 1-84a's top voice is marked, though Salzer and Schachter allow all sixths (p. 4).
- **`HeadMusic::Analysis::Sonority#consonant?` cannot serve as it stands.**
  - It raises `TypeError` (from `root_position`, `inversions[nil]`) on every incomplete chord (⁸₅, ⁸₃, ⁸₆, the tripled tone) and on chords it cannot identify, such as 1-59.
  - It answers false for the major ⁶₃ (E4 G4 C5), the diminished ⁶₃, and the ⁶₄ alike. The ⁶₃ is the chord the book treats as consonant.
  - Its consumers (`pitch_collection.rb`, `pitch_speller`, `harmonic_context.rb`, `avoid_overlapping_voices.rb`) need checking before it changes.
- **Guidelines see one companion.** `VoiceContext#cantus_firmus` is the voice whose role says so, or else the first other voice. Most harmonic guidelines measure only that pair, and none asks for the bass of a chord. `higher_voices`, `lower_voices`, and `bass_voice?` exist in `lib/head_music/style/guideline/voice_context.rb`.
- **ABC `V:cantus firmus` sets the cantus role** (`lib/head_music/notation/abc/header.rb`). A `name="cf"` alone does not.

### Decisions to settle before planning

1. **Who carries a chord's fault.** A guide grades one voice, but an incomplete chord or a bad spacing belongs to the texture. For example, in 1-73 bar 1 the chord D5/A4/D3 (with D3 the cantus) is a doubled fifth. That mark could go to the top voice, the middle voice, or both. *Recommendation:* mark both added voices at that bar. Either could have filled the chord, and the student wrote both.
2. **Which two-part rules carry over.** The book says "the rules of two-part counterpoint continue in force" (p. 32), but the gem's first-species guides are Fux-derived, and Salzer and Schachter differ from them (all sixths, for one). *Recommendation:* build the harmony guide from the existing guidelines, made to measure every pair of voices, and depart from them only where this text says so. That keeps the story from becoming the author split in `split-counterpoint-species-by-author`.
3. **Name and registry.** The existing guide is called `SalzerSchachterCantusFirmus`. *Recommendation:* name these `SalzerSchachterThreePartFirstSpeciesMelody` and `…Harmony`, with a composite registered as `salzer_schachter_three_part_first_species`, because every new rule cites this book.
4. **Fixing `Sonority`.** Rob prefers fixing in place, so repair `consonant?` in this story rather than working around it. That means no raise on incomplete or unidentified chords, and the ⁶₃ answered as the three-part context needs. The open question is whether "consonant" should depend on texture: a ⁶₃ is consonant in three parts, and its fourth is not consonant in two.

### Sources

- Felix Salzer and Carl Schachter, *Counterpoint in Composition* (1969), pp. 25–38, "Three-Part Counterpoint, First Species", and p. 19, "Use of Tied Notes". Pages were confirmed on the rendered scan.
- A Markdown transcription of pp. 25–38, with every example (1-50 to 1-84) in ABC, is in `~/Documents/_music-study/counterpoint/` beside the scan: `Salzer-Schachter-pp25-38-three-part-first-species.md` and `Salzer-Schachter-pp25-38-examples.abc`. It stays out of this repository. Each chord in it was checked with head_music, and the only dissonances are the ones the text presents. Example 1-84d is the Fux–Mozart setting; in bars 8 and 9 the book prints Fux's own bass as small notes.
- Fux's three-voice first species in *Gradus* can serve as a second author's evidence, as evidence rather than oracle: a mark on a Fux line is a finding, not a rule change.
- `references/` has no three-part survey yet. If the plan writes one, it quotes only short passages with page numbers.

## Implementation Plan

[to be filled in by /stories plan]
