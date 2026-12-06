require "spec_helper"

# Page numbers are Kennan's, Counterpoint: Based on Eighteenth-Century
# Practice, 3rd ed.
describe HeadMusic::Style::Guidelines::EighteenthCenturyDissonanceTreatment do
  let(:flow) do
    HeadMusic::Notation::ABC.parse(<<~ABC)
      X:1
      M:4/4
      L:1/4
      K:C
      V:upper
      #{upper}
      V:lower
      #{lower}
    ABC
  end
  let(:upper_voice) { flow.voices.first }
  let(:lower_voice) { flow.voices.last }
  let(:marked_positions) { [upper_voice, lower_voice].map { |voice| positions_marked_in(voice) } }

  def positions_marked_in(voice, guideline = described_class)
    assess(guideline, voice).marks.map { |mark| mark.start_position.to_s }
  end

  shared_examples "no marks in either voice" do
    it "marks neither voice" do
      expect(marked_positions).to eq [[], []]
    end
  end

  context "with a voice alone" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nc d e2|]\n") }

    it "marks nothing" do
      expect(positions_marked_in(flow.voices.first)).to eq []
    end
  end

  describe "resolution by step" do
    context "with a passing tone on a weak beat (p. 39)" do
      let(:upper) { "e f g2|]" }
      let(:lower) { "C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a passing tone on a downbeat (p. 39)" do
      let(:upper) { "e2 g2|f e3|]" }
      let(:lower) { "C4|C4|]" }

      it_behaves_like "no marks in either voice"

      it "is what the free species treatment marks" do
        free_species = HeadMusic::Style::Guidelines::FreeDissonanceTreatment
        expect(positions_marked_in(upper_voice, free_species)).to eq ["2:1:000"]
      end
    end

    context "with an upper neighbor tone (p. 40)" do
      let(:upper) { "e f e2|]" }
      let(:lower) { "C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a lower neighbor tone (p. 40)" do
      let(:upper) { "e d e2|]" }
      let(:lower) { "C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with an appoggiatura, reached by leap on a strong beat (p. 40)" do
      let(:upper) { "g2 d' c'|]" }
      let(:lower) { "C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a suspension tied over (p. 42)" do
      let(:upper) { "c'4-|c' b a2|]" }
      let(:lower) { "E4|D4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a suspension struck again (p. 42)" do
      let(:upper) { "c'4|c' b a2|]" }
      let(:lower) { "E4|D4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a retardation, a suspension resolving upward (p. 42)" do
      let(:upper) { "b4-|b c' e'2|]" }
      let(:lower) { "G4|A4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with two passing tones in a row (p. 45)" do
      let(:upper) { "d c B2|]" }
      let(:lower) { "C D G,2|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a passing tone that resolves to a tritone which moves on" do
      let(:upper) { "d e f2|d4|]" }
      let(:lower) { "B,4|B,4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a passing tone that resolves to a tritone and stops (p. 20)" do
      let(:upper) { "d e f2|]" }
      let(:lower) { "B,4|]" }

      it "marks the passing tone and not the tritone" do
        expect(marked_positions).to eq [["1:2:000"], []]
      end
    end

    context "with a passing tone under a held note" do
      let(:upper) { "e4|]" }
      let(:lower) { "C D E2|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a dissonance left by leap on a strong beat" do
      let(:upper) { "e2 f a|]" }
      let(:lower) { "C4|]" }

      it "marks the voice that attacked it" do
        expect(marked_positions).to eq [["1:3:000"], []]
      end
    end

    # Salzer and Schachter, Counterpoint in Composition, p. 332: voices that
    # pass at once "must at all times be consonant with each other".
    context "with three sevenths in a row" do
      let(:upper) { "e a g f|e4|]" }
      let(:lower) { "C B, A, G,|C4|]" }

      it "marks both voices at each seventh that moves on to another" do
        expect(marked_positions).to eq [["1:2:000", "1:3:000"], ["1:2:000", "1:3:000"]]
      end
    end

    context "with two sevenths in a row" do
      let(:upper) { "e2 g f|e4|]" }
      let(:lower) { "C2 A, G,|C4|]" }

      it "marks both voices at the first" do
        expect(marked_positions).to eq [["1:3:000"], ["1:3:000"]]
      end
    end

    context "with two fourths in a row, the upper voice passing through both" do
      let(:upper) { "e2 g f|e4|]" }
      let(:lower) { "C2 D C|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a note struck again over a long passing tone" do
      let(:upper) { "g c' c' c'|]" }
      let(:lower) { "E D2 C|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a passing tone that resolves as the other voice falls silent" do
      let(:upper) { "c d e2|]" }
      let(:lower) { "C2 z2|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "a suspension with its resolution delayed (p. 68)" do
    context "with a consonant note between the suspension and its resolution" do
      let(:upper) { "c'4-|c' a b2|]" }
      let(:lower) { "E4|D4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a suspension struck again and a consonant note before its resolution" do
      let(:upper) { "c'4|c' a b2|]" }
      let(:lower) { "E4|D4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with the note of resolution dissonant" do
      let(:upper) { "c'4-|c' a b2|]" }
      let(:lower) { "E4|D2 C2|]" }

      it "marks the voice that attacked the suspension's dissonance, and both at the next" do
        expect(marked_positions).to eq [["2:3:000"], ["2:1:000", "2:3:000"]]
      end
    end

    context "with the resolution after the second strong beat" do
      let(:upper) { "c'4-|c' a g a|g2 b2|]" }
      let(:lower) { "E4|D4|G4|]" }

      it "marks the voice that attacked the dissonance" do
        expect(marked_positions).to eq [[], ["2:1:000"]]
      end
    end

    context "with a rest before the resolution" do
      let(:upper) { "c'4-|c' z b2|]" }
      let(:lower) { "E4|D4|]" }

      it "marks the voice that attacked the dissonance" do
        expect(marked_positions).to eq [[], ["2:1:000"]]
      end
    end

    context "with a note struck again after a dissonant preparation" do
      let(:upper) { "b c' c' a|b4|]" }
      let(:lower) { "G D3|G,4|]" }

      it "marks the note both times" do
        expect(marked_positions).to eq [["1:2:000", "1:3:000"], ["1:2:000"]]
      end
    end
  end

  describe "the escape tone (p. 40)" do
    context "with one off the strong beat" do
      let(:upper) { "a b g2|]" }
      let(:lower) { "C2 E2|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with one on a strong beat" do
      let(:upper) { "z a b g|]" }
      let(:lower) { "C3 E|]" }

      it "marks it" do
        expect(marked_positions).to eq [["1:3:000"], []]
      end
    end

    context "with one entering after a rest" do
      let(:upper) { "z b g2|]" }
      let(:lower) { "C2 E2|]" }

      it "marks it, since it has no approach" do
        expect(marked_positions).to eq [["1:2:000"], []]
      end
    end

    context "with its shape in a note already sounding when the dissonance arrives" do
      let(:upper) { "a b2 g|]" }
      let(:lower) { "D2 C2|]" }

      it "marks both voices, the held note as a suspension left unresolved" do
        expect(marked_positions).to eq [["1:2:000"], ["1:3:000"]]
      end
    end
  end

  describe "a suspension left unresolved" do
    let(:lower) { "C2 E2|D2 G,2|C4|]" }

    context "with the note held into a stronger beat" do
      let(:upper) { "e2 c2-|c2 g2|e4|]" }

      it "marks the held note and the note that moved under it" do
        expect(marked_positions).to eq [["1:3:000"], ["2:1:000"]]
      end
    end

    context "with the note held from a beat as strong" do
      let(:upper) { "c4-|c2 g2|e4|]" }
      let(:lower) { "C4|D2 G,2|C4|]" }

      it "marks only the note that moved under it" do
        expect(marked_positions).to eq [[], ["2:1:000"]]
      end
    end
  end

  describe "the anticipation (p. 42)" do
    context "with one on a weaker beat than the note it anticipates" do
      let(:upper) { "b3 c'|c'4|]" }
      let(:lower) { "D4|A,4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a repeated note whose first attack is the stronger" do
      let(:upper) { "b2 c' c'|]" }
      let(:lower) { "D3 A,|]" }

      it "marks the first" do
        expect(marked_positions).to eq [["1:3:000"], []]
      end
    end

    context "with a note struck again under a dissonance leapt to and from" do
      let(:upper) { "e b g2|]" }
      let(:lower) { "C C C2|]" }

      it "marks both, the repeated note anticipating nothing" do
        expect(marked_positions).to eq [["1:2:000"], ["1:2:000"]]
      end

      it "marks the leaping voice alone when the note is held instead" do
        held = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:upper\ne b g2|]\nV:lower\nC4|]\n")

        expect(held.voices.map { |voice| positions_marked_in(voice) }).to eq [["1:2:000"], []]
      end
    end

    context "with a rest before the note it anticipates" do
      let(:upper) { "b2 c' z|c'4|]" }
      let(:lower) { "D4|A,4|]" }

      it "marks it" do
        expect(marked_positions).to eq [["1:3:000"], []]
      end
    end
  end

  describe "changing tones (p. 40)" do
    context "with both neighbors dissonant" do
      let(:upper) { "e f d e|]" }
      let(:lower) { "C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with the figure not returning to its main note" do
      let(:upper) { "e f d c|]" }
      let(:lower) { "C4|]" }

      it "marks the neighbor left by leap" do
        expect(marked_positions).to eq [["1:2:000"], []]
      end
    end
  end

  describe "essential intervals (pp. 30, 32, 44)" do
    context "with an augmented fourth reached and left by leap in both voices" do
      let(:upper) { "e b d'2|]" }
      let(:lower) { "C F D2|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a diminished fifth reached and left by leap in both voices" do
      let(:upper) { "d' f a2|]" }
      let(:lower) { "G, B, D2|]" }

      it_behaves_like "no marks in either voice"
    end

    # "In such cases the essential 4th is acceptable because the implied
    # harmony ... is felt to be in root position from the time the root is
    # first heard in the bass" (p. 32).
    context "with a fourth in a chord whose root the lower voice has sounded" do
      let(:upper) { "b g d'2|]" }
      let(:lower) { "G, D B,2|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with that fourth on a strong beat" do
      let(:upper) { "z b g d'|b4|]" }
      let(:lower) { "z G, D B,|G,4|]" }

      it "marks both voices" do
        expect(marked_positions).to eq [["1:3:000"], ["1:3:000"]]
      end
    end

    context "with a fourth in a chord whose root the lower voice has not sounded" do
      let(:upper) { "f g d'2|]" }
      let(:lower) { "A, D B,2|]" }

      it "marks both voices" do
        expect(marked_positions).to eq [["1:2:000"], ["1:2:000"]]
      end
    end

    context "with a fourth whose root the lower voice sounds only after it" do
      let(:upper) { "g c' e'2|]" }
      let(:lower) { "E G/2 C/2 C2|]" }

      it "marks both voices" do
        expect(marked_positions).to eq [["1:2:000"], ["1:2:000"]]
      end
    end

    context "with a fourth whose root the lower voice sounded before another chord came between" do
      let(:upper) { "e d g c'|e'4|]" }
      let(:lower) { "C B, E G|C4|]" }

      it "marks both voices" do
        expect(marked_positions).to eq [["1:4:000"], ["1:4:000"]]
      end
    end

    # G over D after E over G: the reader cannot choose between iii4/2 and
    # V6/4, so the leaps decide.
    context "with a fourth between two broken chords, on a beat that may be either of two chords" do
      let(:upper) { "e g d'2|]" }
      let(:lower) { "G, D B,2|]" }

      it_behaves_like "no marks in either voice"
    end

    # F over C: ii4/2 or IV6/4.
    context "with a fourth on a beat that may be either of two chords, one of its notes reached by step" do
      let(:upper) { "e f d'2|]" }
      let(:lower) { "G, C F2|]" }

      it "marks both voices" do
        expect(marked_positions).to eq [["1:2:000"], ["1:2:000"]]
      end
    end

    # "Very rarely, the major 2nd and the minor 7th may occur as essential
    # intervals in 2:1, providing that the other members of the implied
    # seventh chord precede or follow closely (Example 13)" (p. 44).
    context "with a minor seventh whose chord the next beat completes" do
      let(:upper) { "c' f d2|]" }
      let(:lower) { "E G, B,2|]" }

      it_behaves_like "no marks in either voice"
    end

    # "The third of the chord is a highly necessary member" (p. 22): F over G
    # with D beside it and no B is no dominant seventh.
    context "with a minor seventh whose chord has its root, fifth, and seventh but no third" do
      let(:upper) { "g' f' d' g'|e'4|]" }
      let(:lower) { "G,2 G,2|C4|]" }

      it "marks the seventh, which steps in and leaps away" do
        expect(marked_positions).to eq [["1:2:000"], []]
      end
    end

    context "with that seventh and the third two beats after it" do
      let(:upper) { "g' f' d' b|c'4|]" }
      let(:lower) { "G,2 G,2|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with the major second of Example 13a, V becoming V4/2" do
      let(:upper) { "B/2 d/2 G/2 B/2 c2|]" }
      let(:lower) { "G, F, E,2|]" }

      it "is explained already by the bass, which passes by step" do
        expect(marked_positions).to eq [[], []]
      end
    end

    context "with the minor seventh of Example 13b, ii7, begun on a weak beat" do
      let(:upper) { "e c/2 A/2 d/2 c/2 B|c4|]" }
      let(:lower) { "C D F G|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    # He prints no meter, and his seventh stands on the first beat printed. He
    # names a weak beat for the fourth alone (p. 32).
    context "with the minor seventh of Example 13b on a strong beat" do
      let(:upper) { "c/2 A/2 d/2 c/2 B2|]" }
      let(:lower) { "D F G2|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with a minor seventh on a strong beat whose chord has no third nearby" do
      let(:upper) { "c2 e2|g4|]" }
      let(:lower) { "D2 G,2|C4|]" }

      it "marks both voices" do
        expect(marked_positions).to eq [["1:1:000"], ["1:1:000"]]
      end
    end

    # Invention No. 1, bar 8, beat 4: each voice steps to its note and leaps
    # from it.
    context "with the seventh of a dominant seventh chord reached by step in both voices" do
      let(:upper) { "d2 d/2 f/2 g/2 f/2|c4|]" }
      let(:lower) { "G,2 B, F/2 G/2|C4|]" }

      it_behaves_like "no marks in either voice"
    end

    # C E G over F A C: each voice leaps through a triad, as consecutive leaps
    # "should involve only notes that form a harmony acceptable in the style
    # being used" (p. 13), but the triads stand on different roots and no one
    # chord of the vocabulary holds both. G over F alone would be the dominant
    # seventh, whose third never sounds.
    context "with a major second between two broken chords on different roots" do
      let(:upper) { "c' g e2|]" }
      let(:lower) { "A, F C2|]" }

      it "marks both voices" do
        expect(marked_positions).to eq [["1:2:000"], ["1:2:000"]]
      end
    end

    context "with a seventh under a chord the reader names and it is no part of, leapt to and from in both voices" do
      let(:upper) { "e/2 c/2 e/2 c/2 e2|]" }
      let(:lower) { "E,/4 C/4 E,/4 C/4 E,/4 C/4 D,/4 C/4 C,2|]" }

      it "marks both voices" do
        expect(marked_positions).to eq [["1:2:480"], ["1:2:480"]]
      end
    end

    context "with a third voice that belongs to another chord" do
      let(:flow) do
        HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:upper\nb g d'2|]\nV:lower\nG, D B,2|]\nV:third\nE4|]\n")
      end
      let(:lower_voice) { flow.voices[1] }

      it "reads the harmony of the two voices it judges" do
        expect(marked_positions).to eq [[], []]
      end
    end

    context "with an essential ninth that both voices leave for a rest while a third voice moves on" do
      let(:flow) do
        HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:upper\na d z e|f4|]\nV:lower\nF C z C|F,4|]\nV:third\nE, E, F, G,|A,4|]\n")
      end
      let(:lower_voice) { flow.voices[1] }

      it "finds no parallel dissonance in the silence that follows" do
        expect(marked_positions).to eq [[], []]
      end
    end

    context "with a fourth one of whose notes is left by step" do
      let(:upper) { "e g c'2|]" }
      let(:lower) { "G, D E2|]" }

      it "is explained by the note that steps to a consonance" do
        expect(marked_positions).to eq [[], []]
      end
    end

    context "with a major seventh between two leaping notes" do
      let(:upper) { "g b e2|]" }
      let(:lower) { "E C G,2|]" }

      it "marks both voices, neither explaining it" do
        expect(marked_positions).to eq [["1:2:000"], ["1:2:000"]]
      end
    end

    # B over C after G over G: the reader cannot choose between I and V, and
    # the leaps do not decide. No chord of the vocabulary holds a major
    # seventh, which with the minor second is "very infrequent" as an
    # essential interval (p. 30).
    context "with a major seventh on a beat that may be either of two chords, leapt to and from in both voices" do
      let(:upper) { "g b e'2|]" }
      let(:lower) { "G, C G,2|]" }

      it "marks both voices" do
        expect(marked_positions).to eq [["1:2:000"], ["1:2:000"]]
      end
    end
  end

  describe "rests" do
    context "with a dissonance followed by a rest" do
      let(:upper) { "c d z e|]" }
      let(:lower) { "C4|]" }

      it "marks it as unresolved" do
        expect(marked_positions).to eq [["1:2:000"], []]
      end
    end

    context "with the same notes and no rest" do
      let(:upper) { "c d e2|]" }
      let(:lower) { "C4|]" }

      it_behaves_like "no marks in either voice"
    end

    context "with the other voice resting" do
      let(:upper) { "c d f2|]" }
      let(:lower) { "C z3|]" }

      it_behaves_like "no marks in either voice"
    end
  end

  describe "grading" do
    let(:upper) { "g b e2|g b e2|]" }
    let(:lower) { "E C G,2|E C G,2|]" }

    it "discounts the grade once for each note and never to nothing" do
      fitness = assess(described_class, upper_voice).fitness
      expect(fitness).to be_within(0.001).of(HeadMusic::PENALTY_FACTOR**2)
    end

    context "with the same two faults in twenty bars" do
      let(:upper) { "g b e2|g b e2|#{"c4|" * 18}]" }
      let(:lower) { "E C G,2|E C G,2|#{"C4|" * 18}]" }

      it "discounts each fault by half as much" do
        fitness = assess(described_class, upper_voice).fitness
        expect(fitness).to be_within(0.001).of(HeadMusic::PENALTY_FACTOR)
      end
    end

    context "with the same two faults in ten bars" do
      let(:upper) { "g b e2|g b e2|#{"c4|" * 8}]" }
      let(:lower) { "E C G,2|E C G,2|#{"C4|" * 8}]" }

      it "discounts each fault in full" do
        fitness = assess(described_class, upper_voice).fitness
        expect(fitness).to be_within(0.001).of(HeadMusic::PENALTY_FACTOR**2)
      end
    end
  end
end
