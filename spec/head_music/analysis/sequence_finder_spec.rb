require "spec_helper"

# Three notes are a model: Salzer and Schachter's example of "so-called
# sequences" in a cantus firmus, Example 1-14 (Counterpoint in Composition,
# p. 9), brackets groups of three tones.
describe HeadMusic::Analysis::SequenceFinder do
  def flow_for(body, meter: "4/4", unit: "1/4")
    HeadMusic::Notation::ABC.parse("X:1\nM:#{meter}\nL:#{unit}\nK:C\n#{body}\n")
  end

  def voices_for(**voices)
    flow_for(voices.map { |name, line| "V:#{name}\n#{line}" }.join("\n"))
  end

  def pitches_of(notes)
    notes.map { |note| note.pitch.to_s }
  end

  def shape(sequence)
    [sequence.statement_count, sequence.model_length, sequence.step.name, sequence.step_direction]
  end

  def places(sequence)
    sequence.statements.map { |statement| statement.position.to_s }
  end

  # The statements a companion moves under, counted from one.
  def shared(sequence)
    sequence.companions.map { |companion| companion.statements.map { |statement| sequence.statements.index(statement) + 1 } }
  end

  let(:finder) { described_class.new(flow) }
  let(:sequences) { finder.sequences }
  let(:found) { sequences.first }

  context "with a pattern stated three times, each a step higher" do
    let(:flow) { flow_for("c d e f|d e f g|e f g a|b2 c'2|]") }

    it "finds one sequence" do
      expect(sequences.length).to eq 1
    end

    it "holds the model" do
      expect([found.model.voice, found.model.position.to_s, pitches_of(found.model.notes)]).to eq [flow.voices.first, "1:1:000", %w[C5 D5 E5 F5]]
    end

    it "counts the statements and places each" do
      expect([found.statement_count, places(found)]).to eq [3, %w[1:1:000 2:1:000 3:1:000]]
    end

    it "measures the offset as a length and in bars" do
      expect([found.offset, found.offset_in_bars]).to eq [1, 1]
    end

    it "names the step and its direction" do
      expect([found.step.name, found.step_direction, found.steps]).to eq ["major second", :ascending, 1]
    end

    it "matches the model in full" do
      expect([found.interval_match, found.duration_match, found.match]).to eq [1.0, 1.0, 1.0]
    end

    it "is free, since the scale changes the size of its steps" do
      expect([found.kind, found.real?]).to eq [:free, false]
    end

    it "stays in the key" do
      expect(found).to be_in_key
    end

    it "is melodic" do
      expect([found.melodic?, found.contrapuntal?, found.companions]).to eq [true, false, []]
    end

    it "ends where the last statement ends" do
      expect([found.position.to_s, found.end_position.to_s, found.index, found.end_index]).to eq ["1:1:000", "4:1:000", 0, 11]
    end
  end

  describe "the shortest model" do
    it "reads six bars that restate one bar as six statements, not three of two bars" do
      flow = flow_for("c e d c|d f e d|e g f e|f a g f|g b a g|a c' b a|g4|]")
      expect(described_class.new(flow).sequences.map { |sequence| shape(sequence) }).to eq [[6, 4, "major second", :ascending]]
    end

    it "reads four bars that restate one bar as four statements" do
      flow = flow_for("c d e f|d e f g|e f g a|f g a b|c'4|]")
      expect(described_class.new(flow).sequences.map { |sequence| shape(sequence) }).to eq [[4, 4, "major second", :ascending]]
    end

    it "reads a model that is itself a figure and its restatement as one sequence" do
      flow = flow_for("c e d c e g f e|d f e d f a g f|c8|]", unit: "1/8")
      expect(described_class.new(flow).sequences.map { |sequence| shape(sequence) }).to eq [[2, 8, "major second", :ascending]]
    end

    it "reads a figure over a held note one bar at a time when no restatement is intact at either length" do
      flow = flow_for("c G E C C2 C2|d A F D D2 C2|e B G E E2 C2|f c A F F2 D2|g d B G G2 E2|c8|]", unit: "1/8")
      expect(described_class.new(flow).sequences.map { |sequence| shape(sequence) }).to eq [[5, 6, "major second", :ascending]]
    end
  end

  describe "two statements" do
    it "suffice when the model varies" do
      flow = flow_for("c e d c|d f e d|g2 e2|c4|]")
      expect(described_class.new(flow).sequences.map { |sequence| shape(sequence) }).to eq [[2, 4, "major second", :ascending]]
    end

    it "do not suffice for a scale fragment, which is one interval in one note value" do
      expect(described_class.new(flow_for("c d e f|d e f g|c'2 g2|c4|]")).sequences).to be_empty
    end

    it "need the second to be whole" do
      expect(described_class.new(flow_for("c e d c|d f e B|c4|]")).sequences).to be_empty
    end

    # Bar 5 of Bach's Invention 1: four notes down the scale, then broken
    # thirds, whose first four keep one interval of the three.
    it "need the second to keep the model's intervals" do
      flow = flow_for("B A G ^F E G ^F A|G B A c B d c e|d8|]", unit: "1/8")
      expect(described_class.new(flow).sequences).to be_empty
    end
  end

  describe "what is not a sequence" do
    {
      "a scale" => ["c d e f g a b c'|d' e' f' g' a' g' f' e'|]", {unit: "1/8"}],
      "broken thirds, a model of two notes" => ["c e d f e g f a|g b a c' b d' c'2|]", {unit: "1/8"}],
      "a trill" => ["c d c d c d c d|e8|]", {unit: "1/8"}],
      "an Alberti figure over one harmony and then another" => ["c g e g c g e g|B g d g B g d g|c8|]", {unit: "1/8"}],
      "repeated notes rising" => ["c c c d d d e e e f f f|g12|]", {meter: "12/8", unit: "1/8"}],
      "a model of two notes" => ["c2 A2|d2 B2|e2 c2|f4|]", {}],
      "a bar repeated at the octave" => ["c e d c|c' e' d' c'|g4|]", {}],
      "a bar repeated at the unison" => ["c e d c|c e d c|g4|]", {}],
      "a pattern restated after other material" => ["c e d c|g a b g|d f e d|c4|]", {}]
    }.each do |title, (body, options)|
      it "finds none in #{title}" do
        expect(described_class.new(flow_for(body, **options)).sequences).to be_empty
      end
    end

    it "finds none in a voice of one note" do
      expect(described_class.new(flow_for("c4|]")).sequences).to be_empty
    end
  end

  it "finds an Alberti figure in sequence" do
    found = described_class.new(flow_for("c g e g d a f a|e b g b c2 c2|]", unit: "1/8")).sequences
    expect(found.map { |sequence| [*shape(sequence), sequence.offset_in_bars] }).to eq [[3, 4, "major second", :ascending, Rational(1, 2)]]
  end

  context "with a passage repeated at the octave that holds a sequence" do
    let(:flow) { flow_for("c e d d f e e g f c|C E D D F E E G F C|]", meter: "10/8", unit: "1/8") }

    it "finds the sequence inside each statement of the repetition" do
      expect(sequences.map { |sequence| [sequence.position.to_s, *shape(sequence)] }).to eq [
        ["1:1:000", 3, 3, "major second", :ascending], ["2:1:000", 3, 3, "major second", :ascending]
      ]
    end
  end

  context "with Salzer and Schachter's Example 1-14" do
    let(:flow) { flow_for("C4|F4|E4|D4|G4|F4|E4|A4|F4|D4|G4|E4|F4|E4|D4|C4|]") }

    it "finds the bracketed groups of three tones, a step apart" do
      expect(sequences.map { |sequence| [sequence.position.to_s, *shape(sequence)] }).to eq [["1:1:000", 3, 3, "major second", :ascending]]
    end

    it "counts the third group, which keeps two of its three tones, at half" do
      expect(found.statements.map { |statement| [statement.length, statement.match] }).to eq [[3, 1.0], [3, 1.0], [2, 0.5]]
    end
  end

  describe "the smallest model" do
    let(:flow) { flow_for("c e d f e g f a|g b a c' b d' c'2|]", unit: "1/8") }

    it "can be lowered to two notes, which makes broken thirds a sequence" do
      found = described_class.new(flow, minimum_model_notes: 2).sequences
      expect(found.map { |sequence| shape(sequence) }).to eq [[7, 2, "major second", :ascending]]
    end

    it "cannot be one note" do
      expect { described_class.new(flow, minimum_model_notes: 1) }.to raise_error(ArgumentError, /minimum_model_notes: must be an Integer of at least 2/)
    end

    it "must be a whole number" do
      expect { described_class.new(flow, minimum_model_notes: 2.5) }.to raise_error(ArgumentError, /minimum_model_notes/)
    end

    it "refuses a model of three notes on one pitch" do
      expect(described_class.new(flow_for("c c c z|d d d z|e e e z|f4|]")).sequences).to be_empty
    end
  end

  describe "a last statement cut short" do
    it "counts from the third statement on when it keeps half the model" do
      found = described_class.new(flow_for("c e d c|d f e d|e g d2|c4|]")).sequences.first
      expect(found.statements.map { |statement| [statement.length, statement.match] }).to eq [[4, 1.0], [4, 1.0], [2, 1 / 3.0]]
    end

    it "reports a sequence that is cut short" do
      found = described_class.new(flow_for("c e d c|d f e d|e g d2|c4|]")).sequences.first
      expect([found.cut_short?, found.end_position.to_s]).to eq [true, "3:3:000"]
    end

    it "does not count when it keeps one note" do
      found = described_class.new(flow_for("c e d c|d f e d|e B c2|c4|]")).sequences.first
      expect([found.statement_count, found.cut_short?, found.end_position.to_s]).to eq [2, false, "3:1:000"]
    end

    it "does not count below half the model" do
      flow = flow_for("c e d c B c|d f e d c d|e g B2 c2|c6|]", meter: "6/4")
      expect(described_class.new(flow).sequences.map(&:statement_count)).to eq [2]
    end
  end

  context "with a changed note inside a statement" do
    let(:flow) { flow_for("c e d c B c d e|d f e d c d f f|e g f e d e f g|c'8|]", unit: "1/8") }

    it "keeps one sequence" do
      expect(sequences.map { |sequence| [sequence.statement_count, sequence.model_length] }).to eq [[3, 8]]
    end

    it "lowers the match of the changed statement" do
      expect(found.statements[1].interval_match).to eq 5 / 7.0
    end

    it "keeps its durations" do
      expect(found.statements[1].duration_match).to eq 1.0
    end

    it "reads the whole statement after it against the model, not against the changed one" do
      expect(found.statements.map { |statement| [statement.length, statement.match] }.last).to eq [8, 1.0]
    end

    it "reads that statement whole when the line ends with it" do
      found = described_class.new(flow_for("c e d c B c d e|d f e d c d f f|e g f e d e f g|]", unit: "1/8")).sequences.first
      expect(found.statements.map(&:length)).to eq [8, 8, 8]
    end
  end

  context "with a pickup that keeps its pitch while the pattern moves" do
    let(:flow) { flow_for("z G c e|d z2 G|d f e z|c4|]") }

    it "takes the pickup into the model as the statement's changed first note" do
      expect([pitches_of(found.model.notes), pitches_of(found.statements.last.notes)]).to eq [%w[G4 C5 E5 D5], %w[G4 D5 F5 E5]]
    end

    it "reads the step from the body of the pattern" do
      expect([found.step.name, found.step_direction, found.statements.last.interval_match]).to eq ["major second", :ascending, 2 / 3.0]
    end
  end

  # Each statement agrees with the one before it only from its second note,
  # so the matcher finds the first pair and the second pair apart.
  context "with a pickup that keeps its pitch through three statements" do
    let(:flow) { flow_for("G c e d z4|G d f e z4|G e g f z4|c8|]", unit: "1/8") }

    it "reads one sequence of three statements" do
      expect(sequences.map { |sequence| shape(sequence) }).to eq [[3, 4, "major second", :ascending]]
    end

    it "counts the pickup as each restatement's changed note" do
      expect(found.statements.map(&:interval_match)).to eq [1.0, 2 / 3.0, 2 / 3.0]
    end
  end

  describe "two sequences of one model length" do
    it "stay apart when the second is cut at another note" do
      found = described_class.new(flow_for("c e d c d f e d|e g f e a g g f|b a c'6|]", unit: "1/8")).sequences
      expect(found.map { |sequence| [sequence.position.to_s, *shape(sequence)] }).to eq [
        ["1:1:000", 3, 4, "major second", :ascending], ["2:2:000", 2, 4, "major second", :ascending]
      ]
    end

    it "stay apart when other notes lie between them" do
      found = described_class.new(flow_for("c e d c d f e d|G2 A2 B2 G2|g f e c g f e d|a g f e b a g2|c8|]", unit: "1/8")).sequences
      expect(found.map { |sequence| [sequence.position.to_s, *shape(sequence)] }).to eq [
        ["1:1:000", 2, 4, "major second", :ascending], ["3:2:480", 3, 4, "major second", :ascending]
      ]
    end
  end

  context "with a change of step" do
    let(:flow) { flow_for("c e d c|d f e d|e g f e|a c' b a|g4|]") }

    it "ends the sequence, and does not read two loose statements of eight notes" do
      expect(sequences.map { |sequence| [*shape(sequence), sequence.end_position.to_s] }).to eq [[3, 4, "major second", :ascending, "4:1:000"]]
    end
  end

  # Bars 18 to 20 of Bach's Invention 1: the motive on D and on C, and then
  # on E and on G.
  context "with two statements whose second begins a longer sequence" do
    let(:flow) { flow_for("d e f g e f d e|c d e f d e c d|e f g a f g e f|g a b c' a b g2|c'8|]", unit: "1/8") }

    it "gives the statement they share to the longer sequence" do
      expect(sequences.map { |sequence| [sequence.position.to_s, *shape(sequence)] }).to eq [["2:1:000", 3, 8, "major third", :ascending]]
    end
  end

  context "with two statements whose second begins two more at another step" do
    let(:flow) { flow_for("c e d c|d f e d|a c' b a|g4|]") }

    it "leaves the statement they share with the first two" do
      expect(sequences.map { |sequence| [sequence.position.to_s, *shape(sequence)] }).to eq [["1:1:000", 2, 4, "major second", :ascending]]
    end
  end

  context "with a pair, then three statements by thirds, then four falling by step, each joined by a statement" do
    let(:flow) { flow_for("F A G B G G B A c A B d c e c d f e g e c e d f d B d c e c A c B d B C|]", unit: "1/8") }

    it "reads the three whole, though the pair hands them its last statement" do
      thirds = sequences.detect { |sequence| sequence.steps == 2 }
      expect([thirds.position.to_s, thirds.statement_count, thirds.statements.map(&:intact?)]).to eq ["1:3:480", 3, [true, true, true]]
    end
  end

  context "with three statements whose last could begin a longer sequence at another step" do
    let(:flow) { flow_for("e2 f|f2 g|g2 a|b2 c'|d'2 e'|f'2 g'|a'2 b'|c'3|]", meter: "3/8", unit: "1/8") }
    let(:sequences) { described_class.new(flow, minimum_model_notes: 2).sequences }

    it "keeps the last statement with the three, as only a pair hands its statement on" do
      expect(sequences.map { |sequence| [sequence.position.to_s, sequence.statement_count, sequence.steps] })
        .to eq [["1:1:000", 3, 1], ["4:1:000", 4, 2]]
    end
  end

  context "with uneven spacing between statements" do
    let(:flow) { flow_for("c e d2|d f e2|e g f2-|f4|f a g2|c4|]") }

    it "ends the sequence where the distance changes" do
      expect(sequences.map { |sequence| [sequence.statement_count, sequence.end_position.to_s] }).to eq [[3, "5:1:000"]]
    end
  end

  # Cut every three notes, the same stretch reads F G F, G A G, and then
  # A G A and B A B, which turn the figure upside down.
  context "with a pattern of five notes that a shorter cut would read as four statements" do
    let(:flow) { flow_for("f g f g f g a g|a g a b a b a2|c8|]", unit: "1/8") }

    it "takes no slice that keeps none of the model's intervals as a statement" do
      expect(sequences.map { |sequence| shape(sequence) }).to eq [[3, 5, "major second", :ascending]]
    end
  end

  describe "a statement measured against the model" do
    def matches(body)
      described_class.new(flow_for(body)).sequences.map { |sequence| [sequence.position.to_s, sequence.statements.map { |statement| statement.match.round(2) }] }
    end

    it "keeps a pickup's pitch as each restatement's changed note where no rest sets the pattern off" do
      expect(matches("G c e d|G d f e|G e g f|c4|]")).to eq [["1:1:000", [1.0, 0.83, 0.83]]]
    end

    it "finds a whole statement after one with a changed note" do
      expect(matches("c e d c|d f e d|e g e e|f a g f|c'4|]")).to eq [["1:1:000", [1.0, 1.0, 0.67, 1.0]]]
    end

    it "keeps a last statement whose rhythm changes" do
      expect(matches("c e d c|d f e d|e>g f e|c4|]")).to eq [["1:1:000", [1.0, 1.0, 0.67]]]
    end

    it "keeps a middle statement whose rhythm changes" do
      expect(matches("c e d c|d>f e d|e g f e|c4|]")).to eq [["1:1:000", [1.0, 0.67, 1.0]]]
    end

    it "ends at a statement with two changed notes and nothing whole after it" do
      expect(matches("c e d c|d f e d|e a c e|c4|]")).to eq [["1:1:000", [1.0, 1.0]]]
    end

    it "counts no three statements where each changes the model at another note" do
      expect(matches("A d A B|c G A d|B4|]")).to eq [["1:2:000", [1.0, 1.0]]]
    end

    it "finds none in two statements whose second is changed and then followed by the model's next move" do
      expect(matches("c e d c|d f e B|c4|]")).to be_empty
    end
  end

  # Three notes lead in at the level of the sequence, so the passage reads
  # as well from the lead-in, with a fourth statement cut short.
  describe "a lead-in at the level of the sequence" do
    it "begins the model on the downbeat" do
      found = described_class.new(flow_for("z d c B|c e d c|d f e d|e g f e|c4|]")).sequences
      expect(found.map { |sequence| [sequence.position.to_s, *shape(sequence)] }).to eq [["2:1:000", 3, 4, "major second", :ascending]]
    end

    it "takes a downbeat for the first of the bar, not a later part of its first beat" do
      body = "z d c B A c B A|c e d c B d c B|d f e d c e d c|e g f e d f e d|c8|]"
      found = described_class.new(flow_for(body, unit: "1/8")).sequences
      expect(found.map { |sequence| [sequence.position.to_s, sequence.statements.map(&:length)] }).to include ["2:1:000", [8, 8, 8]]
    end

    it "reads a last statement cut short where the model began on the downbeat" do
      found = described_class.new(flow_for("c e d c|d f e d|e g f e|f a c2|]")).sequences
      expect(found.map { |sequence| [sequence.position.to_s, sequence.statements.map(&:length)] }).to eq [["1:1:000", [4, 4, 4, 2]]]
    end
  end

  # C5 B4 A4 and B4 A4 G4 keep every interval too, and begin on the
  # downbeat, but the quarter note is no part of the figure in eighths.
  describe "a lead-in of another note value" do
    it "begins the model after it, where the statements match in rhythm as well" do
      found = described_class.new(flow_for("c2 B A B A|G A G F z2|]", meter: "3/4", unit: "1/8")).sequences
      expect(found.map { |sequence| [sequence.position.to_s, sequence.statements.map(&:length)] }).to eq [["1:2:000", [3, 3, 2]]]
    end
  end

  # G F E leads in, and is also how the model ends, so the line follows
  # itself from the lead-in on.
  context "with a lead-in that echoes the end of the model" do
    let(:flow) { flow_for("g f e c e g f e|d f a g f e g b|a g c'6|]", unit: "1/8") }

    it "begins the model where the pattern begins" do
      expect(sequences.map { |sequence| [sequence.position.to_s, *shape(sequence), sequence.match] }).to eq [["1:2:480", 3, 5, "major second", :ascending, 1.0]]
    end
  end

  describe "a figure repeated and then moved" do
    it "takes the repetition as the model, at the unison" do
      found = described_class.new(flow_for("c e d c|c e d c|d f e d|e g f e|c4|]")).sequences
      expect(found.map { |sequence| [sequence.position.to_s, *shape(sequence), sequence.match] }).to eq [["2:1:000", 3, 4, "major second", :ascending, 1.0]]
    end

    it "takes the repetition as the model, at the octave" do
      found = described_class.new(flow_for("C E D C|c e d c|d f e d|e g f e|c4|]")).sequences
      expect(found.map { |sequence| [sequence.position.to_s, *shape(sequence)] }).to eq [["2:1:000", 3, 4, "major second", :ascending]]
    end

    it "takes the last of three repetitions as the model" do
      found = described_class.new(flow_for("c e d c|c e d c|c e d c|d f e d|e g f e|g4|]")).sequences
      expect(found.map { |sequence| [sequence.position.to_s, *shape(sequence)] }).to eq [["3:1:000", 3, 4, "major second", :ascending]]
    end

    it "takes the last of four repetitions as the model" do
      found = described_class.new(flow_for("c e d c|c e d c|c e d c|c e d c|d f e d|e g f e|g4|]")).sequences
      expect(found.map { |sequence| [sequence.position.to_s, *shape(sequence)] }).to eq [["4:1:000", 3, 4, "major second", :ascending]]
    end
  end

  context "with rests between statements" do
    let(:flow) { flow_for("c e d z|d f e z|e g f z|c4|]") }

    it "reads through them" do
      expect([shape(found), found.offset_in_bars]).to eq [[3, 3, "major second", :ascending], 1]
    end
  end

  context "with a pattern that keeps its semitones and leaves the key" do
    let(:flow) { flow_for("c d e c|d e ^f d|e ^f ^g e|c4|]") }

    it "is real" do
      expect([found.kind, found.exact_match]).to eq [:real, 1.0]
    end

    it "leaves the key" do
      expect(found).not_to be_in_key
    end
  end

  describe "the voices that move with a sequence" do
    let(:pattern) { "e g f e|d f e d|c e d c|B4|c4|]" }
    let(:flow) { voices_for(upper: pattern, lower: bass) }
    let(:found) { finder.in(flow.voices.first).first }

    context "with a pattern in tenths over a descending bass" do
      let(:bass) { "C4|B,4|A,4|G,4|C4|]" }

      it "is contrapuntal" do
        expect([found.contrapuntal?, found.melodic?]).to eq [true, false]
      end

      it "names the voice and the statements it shares" do
        expect([found.companions.map(&:voice), shared(found)]).to eq [[flow.voices.last], [[1, 2, 3]]]
      end

      it "lists every voice, the sequence's own first" do
        expect(found.voices).to eq flow.voices
      end

      it "finds no sequence in the bass, which has no pattern of its own" do
        expect(finder.in(flow.voices.last)).to be_empty
      end
    end

    context "with a bass falling by fifths" do
      let(:bass) { "A,2 D2|G,2 C2|F,2 B,2|G,4|C4|]" }

      it "moves with all three statements" do
        expect(shared(found)).to eq [[1, 2, 3]]
      end
    end

    context "with a held note below" do
      let(:bass) { "C4-|C4-|C4|G,4|C4|]" }

      it "is melodic" do
        expect(found).to be_melodic
      end
    end

    context "with a free bass" do
      let(:bass) { "C2 E2|F2 D2|G2 C2|G,4|C4|]" }

      it "is melodic" do
        expect(found).to be_melodic
      end
    end

    context "with a bass that moves with two statements of three" do
      let(:bass) { "C4|B,4|F4|G,4|C4|]" }

      it "names the two" do
        expect(shared(found)).to eq [[1, 2]]
      end
    end

    context "with a bass that moves with the last two statements" do
      let(:bass) { "F4|B,4|A,4|G,4|C4|]" }

      it "names the two" do
        expect(shared(found)).to eq [[2, 3]]
      end
    end

    context "with a bass that adds notes under a later statement" do
      let(:bass) { "C4|B,2 D2|A,4|G,4|C4|]" }

      it "moves with the statements whose notes it keeps" do
        expect(shared(found)).to eq [[1, 2]]
      end
    end

    context "with a bass that moves with it twice, the second time for longer" do
      let(:pattern) { "e g f e|d f e d|c e d c|B d c B|A c B A|G4|c4|]" }
      let(:bass) { "C4|B,4|F4|E4|D4|G,4|C4|]" }

      it "names the longer run of statements" do
        expect(shared(found)).to eq [[3, 4, 5]]
      end
    end

    context "with a bass that moves with it twice for as long" do
      let(:pattern) { "e g f e|d f e d|c e d c|B d c B|c4|]" }
      let(:bass) { "C4|B,4|F4|E4|C4|]" }

      it "names the earlier run" do
        expect(shared(found)).to eq [[1, 2]]
      end
    end

    context "with a bass that moves on under a statement cut short" do
      let(:pattern) { "c e d c|d f e d|e g d2|c4|]" }
      let(:bass) { "C4|D4|E4|C4|]" }

      it "names the whole statements only" do
        expect([found.statement_count, shared(found)]).to eq [3, [[1, 2]]]
      end
    end

    context "with a bass a beat late and a pattern of its own" do
      let(:bass) { "z C E D|z B, D C|z A, C B,|G,4|C4|]" }

      it "names each voice as moving with the other's sequence" do
        expect(sequences.map { |sequence| [sequence.voice, sequence.companions.map(&:voice), shared(sequence)] }).to eq [
          [flow.voices.first, [flow.voices.last], [[1, 2, 3]]], [flow.voices.last, [flow.voices.first], [[1, 2, 3]]]
        ]
      end

      it "orders the sequences by position" do
        expect(sequences.map { |sequence| sequence.position.to_s }).to eq %w[1:1:000 1:2:000]
      end

      it "answers one voice's sequences" do
        expect(finder.in(flow.voices.last).map(&:voice)).to eq [flow.voices.last]
      end
    end
  end

  # "A series or chain of suspensions forms the closest permissible
  # approximation to the sequence in species counterpoint" (Salzer and
  # Schachter, p. 84): an approximation, since neither voice has a pattern.
  context "with an undecorated chain of 7-6 suspensions" do
    let(:flow) { voices_for(upper: "z2 c2-|c2 B2-|B2 A2-|A2 G2-|G2 ^F2|G4|]", lower: "E4|D4|C4|B,4|A,4|G,4|]") }

    it "holds no sequence" do
      expect(sequences).to be_empty
    end
  end

  context "with three voices" do
    let(:flow) do
      voices_for(upper: "e g f e|d f e d|c e d c|B4|c4|]", middle: "c4|B4|A4|G4|G4|]", lower: "z C E D|z B, D C|z A, C B,|G,4|C4|]")
    end

    it "finds the sequences of each voice" do
      expect(sequences.map(&:voice)).to eq [flow.voices.first, flow.voices.last]
    end

    it "names both other voices as moving with the upper voice's sequence" do
      expect(sequences.first.companions.map(&:voice)).to eq flow.voices.drop(1)
    end

    it "orders the sequences of the flow by position, not by voice" do
      late = voices_for(upper: "c4|e g f e|d f e d|c4|]", lower: "C E D C|B, D C B,|C4|C4|]")
      expect(described_class.new(late).sequences.map(&:voice)).to eq late.voices.reverse
    end

    it "orders one voice's sequences by position, not by length" do
      flow = flow_for("c e d c|d f e d|g4|g b a g|a c' b a|b d' c' b|c'4|]")
      found = described_class.new(flow).in(flow.voices.first)
      expect(found.map { |sequence| [sequence.position.to_s, sequence.statement_count] }).to eq [["1:1:000", 2], ["4:1:000", 3]]
    end

    it "orders sequences that begin together by voice" do
      together = voices_for(upper: "e g f e|d f e d|c4|]", lower: "C E D C|B, D C B,|C4|]")
      expect(described_class.new(together).sequences.map(&:voice)).to eq together.voices
    end
  end

  describe "#candidates" do
    let(:flow) { flow_for("c e d c|d f e d|e g f e|f a g f|c4|]") }

    it "holds every reading, the longer models among them" do
      expect(finder.candidates(flow.voices.first).map(&:model_length).uniq.sort).to eq [4, 8]
    end

    it "holds no restatement at the unison or the octave" do
      octaves = flow_for("c e d c|c' e' d' c'|g4|]")
      expect(described_class.new(octaves).candidates(octaves.voices.first)).to be_empty
    end
  end
end
