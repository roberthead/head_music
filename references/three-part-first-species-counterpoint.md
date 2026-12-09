# Three-Part First Species Counterpoint: Reference

The rules of three-part first species as Felix Salzer and Carl Schachter give them in *Counterpoint in Composition* (1969), pp. 25–38, "Three-Part Counterpoint, First Species", with p. 19, "Use of Tied Notes". Each rule is listed with its page, the guideline that holds it, and its strength. Page numbers are the book's and were checked on the printed page.

The guides are `ThreePartFirstSpeciesMelody` and `ThreePartFirstSpeciesHarmony`, registered with the composite `three_part_first_species`.

---

## 1. Premise

Three voices are not three pairs. A second or seventh between two voices is a dissonance wherever it lies, but a fourth is a dissonance only above the lowest voice, and a rule about similar motion or about the balance of perfect and imperfect consonances asks which voices are the outer ones. So the harmony guide reads the flow as a series of chords, each from its lowest note up, and judges a chord's fault once for the texture.

The outer voices are the highest and lowest sounding in each chord. Where voices cross, the voice sounding lowest is the bass of that chord.

A moment at which one of the voices is silent is not a chord, and the chord rules pass over it.

---

## 2. The Chord

| Rule | Page | Guideline | Tier | Strength |
|---|---|---|---|---|
| Every chord is a major or minor triad in 5/3 or 6/3 position, or an incomplete chord. A fourth between the upper voices is consonant where the bass supports it. | 27, 29 | `ConsonantChords` | primary | strong |
| The diminished 6/3 is used "as if it were a consonance": its tritone lies between the upper voices. | 27 | `ConsonantChords` | primary | strong |
| The diminished triad in root position, the augmented triad and its 6/3, the 6/4, and a chord that is no triad (Example 1-59) are dissonant. | 27–28 | `ConsonantChords` | primary | strong |
| Incomplete chords are not to be used "without reason or excessively (no more than two such chords in immediate succession is a good rule of thumb)". | 28 | `LimitConsecutiveIncompleteChords.with(maximum: 2)` | primary | weak |
| A tripled tone belongs to the first and last bars only (Example 1-63). | 28–29 | `AvoidTripledTones` | primary | strong |
| The fifth with doubling "should not occur in the middle of an exercise", but "Very occasionally, for the sake of a good voice leading", it may. | 29 | `AvoidOpenFifthChords` | primary | weak |
| A unison occurs only in the first and last bars. | 29–30 | `NoUnisonsInMiddle` | primary | strong |
| "The leading tone must not be doubled under any circumstances." | 30 | `AvoidDoubledLeadingTone.with(passing: false)` | primary | strong |

`Analysis::Sonority#consonant?` answers the theory: a sonority is consonant when every interval above its bass is consonant and every interval between its upper pitches is consonant, a perfect fourth counted as consonant there. It calls the diminished 6/3 dissonant, as the book does ("Strictly speaking this is not true", of its listing among the consonant chords, p. 27), and the guideline admits the chord.

---

## 3. Spacing

| Rule | Page | Guideline | Tier | Strength |
|---|---|---|---|---|
| Between the first bar and the last, the outer voices lie at least a fifth apart. | 30 | `LimitOuterVoiceSpacing` | primary | strong |
| The outer voices lie no more than two octaves apart, except at a climax. | 30 | `LimitOuterVoiceSpacing` | primary | strong |
| The upper voices keep "within the compass of an octave", as a general rule. | 30 | `KeepUpperVoicesWithinOctave` | primary | weak |
| A wider spacing reached by the top voice rising as the middle falls is allowed (Example 1-70, printed on p. 31). | 30 | `KeepUpperVoicesWithinOctave` | primary | weak |

The climax is read from the notes: a chord whose top note is its voice's highest, or whose lowest note is its voice's lowest. The exception for a wide upper spacing covers the chord so entered and not the chords that keep the spacing after it.

---

## 4. The Outer Voices and Motion

| Rule | Page | Guideline | Tier | Strength |
|---|---|---|---|---|
| The outer voices balance perfect and imperfect intervals, "with the latter predominating" (Example 1-73). | 31 | `PreferImperfectOuterIntervals` | secondary | weak |
| "The prohibition of more than three consecutive intervals of the same kind between any two parts must also be maintained" (Example 1-72). | 17, 32 | `LimitParallelImperfectConsonances.with(maximum: 3)` | secondary | weak |
| Parallel and antiparallel fifths, octaves, and unisons are as incorrect in three voices as in two. | 32 | `NoParallelPerfectOnDownbeats` | secondary | strong |
| "A progression from unison to octave (or the reverse) should be avoided." | 18 | `NoParallelPerfectOnDownbeats` | secondary | strong |
| Between the outer voices, similar motion into a perfect consonance is judged as in two parts. | 32 | `LimitSimilarMotionToPerfection` | secondary | strong |
| Between an inner voice and an outer one it is allowed when "the remaining outer voice must move in contrary direction" (Example 1-74) and, for the top and middle voices, "the top voice must not move by skip" (Example 1-75). | 32 | `LimitSimilarMotionToPerfection` | secondary | strong |
| Similar motion into the final octave is acceptable "even between outer parts" over a bass leap of a fourth or fifth (Example 1-80). | 34 | `LimitSimilarMotionToPerfection` | secondary | strong |

The balance of the outer voices is marked when at least half of the outer intervals are perfect, every chord counted, the first and last among them. That is the count by which Example 1-73 fails, with six of eleven. Counting the middle bars alone would pass it, with four of nine.

A voice that holds its note, or strikes the same pitch again, has not moved, for the motion and parallel rules alike.

---

## 5. Beginning, Cadence, and Close

| Rule | Page | Guideline | Tier | Strength |
|---|---|---|---|---|
| The first bar has the tonic in the lowest voice. "No tone should be doubled but the tonic." The top voice may take the third (Example 1-77). | 32–33 | `FrameWithTonicChords` | primary | strong |
| The last chord is held to the same: neither end is a 6/3 or a sixth with doubling. | 27, 29, 30 | `FrameWithTonicChords` | primary | strong |
| The bar before the last holds the leading tone, raised in minor, and the second degree, in "a complete sonority of three tones" that is consonant, and both "move to the tonic" by step (Examples 1-78 to 1-80). | 33–34 | `LeadingToneCadence` | primary | strong |
| The natural seventh degree is kept out of the bar before the raised one, in the same voice or in another. | 34 | `AvoidCrossRelations` | primary | strong |

`LeadingToneCadence` reads the leading tone by mode as `ClausulaVera` does: a half step below the tonic, and in Phrygian the whole step below, where the half step lies above.

---

## 6. The Added Voices

The melody guide holds each added voice to the melodic craft of the two-part species, with these differences.

| Rule | Page | Guideline | Tier | Strength |
|---|---|---|---|---|
| "In first species the occasional use of ties is possible." A tied whole note is one note that sounds in two bars. | 19 | `OnePerBarWithTies` | primary | strong |
| "The student should not tie more than two consecutive whole notes. And he should endeavor to use the ties not more than twice." | 19 | `LimitTies.with(maximum: 2)` | primary | weak |
| The usable intervals include "major and minor sixths". | 4 | `SingableIntervals`, both sixths in both directions | secondary | strong |

A pitch struck again is counted as a tie, since the passage on ties speaks of "tied (or repeated) notes" together.

How a voice begins and ends is judged as a chord, so the guide leaves out `EndOnTonic`, `StartOnPerfectConsonance`, and `StepUpToFinalNote`: an upper voice may open on the third and close on the third or fifth, and the bass may leap to its final.

`ConsonantClimax` allows a voice a low point for its climax where that note sounds beneath every other voice, and `StepOutOfUnison` finds a unison with whichever voice shares it.

---

## 7. The Book's Exercises

The exercises are a fixture, `SALZER_SCHACHTER_THREE_PART_FIRST_SPECIES_EXAMPLES` in `spec/support/salzer_schachter_three_part_examples.rb`, and `spec/head_music/style/guide_three_part_first_species_examples_spec.rb` pins every mark the guide draws on them. The book's own exercises break rules its text states.

| Exercise | Mark | Rule |
|---|---|---|
| 1-83 | none from the harmony guide; the top voice's long rise from the melody guide | |
| 1-84a | four incomplete chords in a row, bars 4–7 | "no more than two" (p. 28) |
| 1-84b | upper voices more than an octave apart in bars 6 and 7, bar 5 excused as the chord entered contrarily | p. 30 |
| 1-84b | the bass climbs a sixth by step before its one turn | melodic craft kept from two parts |
| 1-84c | three incomplete chords in a row, bars 5–7 | p. 28 |
| 1-84c | four tenths between the middle voice and the bass, bars 3–6 | "more than three" (p. 32) |
| 1-84d, either bass | six of eleven outer intervals perfect | p. 31 |
| 1-84d, the bass as printed | similar motion into the fifth of bar 10, the top voice falling too | p. 32 |
| 1-84d, either bass | the top voice peaks on the second degree, and the bass moves by step in three of its ten progressions | melodic craft kept from two parts; the book faults only a peak on the leading tone (p. 8) |

Example 1-84d is Fux's exercise with a bass by Mozart. With Fux's own bass, the small notes of bars 8 and 9, the similar motion is offset by the top voice and draws no mark.

The faults the text itself points out are marked: the tripled tone of Example 1-63a, the four tenths of Example 1-72, the perfect outer intervals of Example 1-73, and the top voice's skip in the first two progressions of Example 1-75. Example 1-82 draws a mark for its top voice's three ties and grades below its revision, Example 1-83. The sixth with doubling in its fourth bar and its bass's recurring A are gains the text describes in the revision, not rules it states, and draw none.

How firmly the text words the rules its exercises break:

- The run of incomplete chords is "a good rule of thumb" (p. 28), so the guideline is weak.
- The upper voices' octave is a general rule with an exception (p. 30), so the guideline is weak.
- The run of like intervals is a "prohibition" (p. 32) that the two-part chapter gives "in general" (p. 17). The guideline is weak, as a fourth third in a row breaks no law of consonance.
- The balance of the outer voices is a "should" (p. 31), so the guideline is weak.
