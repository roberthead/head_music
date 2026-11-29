require "spec_helper"

describe HeadMusic::Analysis::ImitationFinder do
  def flow_for(**voices)
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\n" + voices.map { |name, line| "V:#{name}\n#{line}\n" }.join)
  end

  def pitches_of(notes)
    notes.map { |note| note.pitch.to_s }
  end

  let(:subject_line) { "c2 d2|e f g2|a2 g2|f e d2|c4|]" }
  let(:finder) { described_class.new(flow) }
  let(:upper) { flow.voices.first }
  let(:lower) { flow.voices.last }
  let(:found) { finder.imitations.first }

  context "with a real imitation at the octave after one bar" do
    let(:flow) { flow_for(upper: subject_line, lower: "z4|C2 D2|E F G2|A2 G2|F2 D2|C4|]") }

    it "names the leader and the follower" do
      expect([found.leader, found.follower]).to eq [upper, lower]
    end

    it "places both passages" do
      expect([found.leader_position, found.follower_position].map(&:to_s)).to eq %w[1:1:000 2:1:000]
    end

    it "holds the notes of both passages" do
      expect([found.leader_notes, found.follower_notes]).to eq [upper.notes.first(8), lower.notes.first(8)]
    end

    it "measures the delay as a length and in bars" do
      expect([found.delay, found.delay_in_bars]).to eq [1, 1]
    end

    it "names the transposition and its direction" do
      expect([found.transposition.name, found.transposition_direction]).to eq ["perfect octave", :descending]
    end

    it "matches in full" do
      expect([found.interval_match, found.duration_match]).to eq [1.0, 1.0]
    end

    it "is real and unchanged" do
      expect([found.real?, found.changes]).to eq [true, []]
    end

    it "reports a follower that departs at the end up to where it departs, at a full match" do
      expect([found.length, upper.notes.length, found.follower_end_position.to_s, found.match]).to eq [8, 11, "5:3:000", 1.0]
    end
  end

  context "with a tonal answer" do
    let(:flow) { flow_for(upper: "z4|z4|g2 c'2|e' d' c' b|a g a b|c'4|]", lower: "C2 G2|A G F E|D C D E|F2 D2|G2 G,2|C4|]") }

    it "takes the changed head into the passage, back to the follower's entry" do
      expect([found.leader, found.leader_index, found.follower_index, found.length]).to eq [lower, 0, 0, 11]
    end

    it "lowers the share of intervals and keeps the share of durations" do
      expect([found.interval_match, found.duration_match, found.kind]).to eq [0.8, 1.0, :tonal]
    end

    it "reports the level of the body, not of the changed head" do
      expect([found.transposition.name, found.transposition_direction]).to eq ["perfect twelfth", :ascending]
    end

    context "when the follower has already begun" do
      let(:flow) { flow_for(upper: "z4|z2 e2|g2 c'2|e' d' c' b|a g a b|c'4|]", lower: "C2 G2|A G F E|D C D E|F2 D2|G2 G,2|C4|]") }

      it "starts the passage where the lines agree" do
        expect([found.leader_index, found.follower_index, found.length, found.interval_match]).to eq [2, 3, 9, 1.0]
      end
    end

    context "when the head is changed some other way" do
      let(:flow) { flow_for(upper: "z4|z4|g2 b2|e' d' c' b|a g a b|c'4|]", lower: "C2 G2|A G F E|D C D E|F2 D2|G2 G,2|C4|]") }

      it "starts the passage where the lines agree" do
        expect([found.leader_index, found.follower_index, found.length, found.interval_match]).to eq [2, 2, 9, 1.0]
      end
    end

    context "when the head changes the rhythm too" do
      let(:flow) { flow_for(upper: "z4|z4|g3 c'|e' d' c' b|a g a b|c'4|]", lower: "C2 G2|A G F E|D C D E|F2 D2|G2 G,2|C4|]") }

      it "starts the passage where the lines agree" do
        expect([found.leader_index, found.follower_index, found.length, found.duration_match]).to eq [2, 2, 9, 1.0]
      end
    end
  end

  context "with an inversion" do
    let(:flow) { flow_for(upper: subject_line, lower: "z4|g2 f2|e d c2|B2 c2|d2 B2|c4|]") }

    it "reports the change" do
      expect([found.changes, found.length, found.interval_match]).to eq [[:inversion], 8, 1.0]
    end

    it "is not real" do
      expect(found.kind).to eq :free
    end
  end

  context "with an augmentation" do
    let(:flow) { flow_for(upper: "c d e f|d e c g|a g f e|d2 d2|c4|]", lower: "z4|C2 D2|E2 F2|D2 E2|C2 G2|C4|]") }

    it "reports the change and the scale" do
      expect([found.changes, found.duration_scale, found.length]).to eq [[:augmentation], 2, 8]
    end
  end

  context "with a diminution" do
    let(:flow) { flow_for(upper: "C2 D2|E2 F2|D2 E2|C2 G2|A4|c4|]", lower: "z4|z4|c d e f|d e c g|a g f e|c4|]") }

    it "reports the change and the scale" do
      expect([found.changes, found.duration_scale, found.length]).to eq [[:diminution], Rational(1, 2), 9]
    end
  end

  context "with a rest inside the leader's passage" do
    let(:flow) { flow_for(upper: "c z d e|f2 g2|a2 g2|f e d2|c4|]", lower: "z4|C2 D E|F2 G2|A2 G2|F2 D2|C4|]") }

    it "reads through the rest" do
      expect([found.length, found.real?]).to eq [8, true]
    end
  end

  context "with one changed note inside the passage" do
    context "when three moves agree on each side" do
      let(:flow) { flow_for(upper: subject_line, lower: "z4|C2 D2|E F G2|B2 G2|F E D2|C4|]") }

      it "bridges the change at a lower match" do
        expect([found.length, found.interval_match, found.duration_match]).to eq [11, 0.8, 1.0]
      end
    end

    context "when only two moves agree before it" do
      let(:flow) { flow_for(upper: subject_line, lower: "z4|C2 D2|E A G2|A2 G2|F2 D2|C4|]") }

      it "finds nothing" do
        expect(finder.candidates).to be_empty
      end
    end
  end

  context "with two changed notes in a row inside the passage" do
    let(:flow) do
      flow_for(
        upper: "c2 d2|e f g2|a2 g2|f e d2|c2 e2|g f e d|c4|]",
        lower: "z4|C2 D2|E F G2|A2 G2|B B D2|C2 E2|G F E D|C4|]"
      )
    end
    let(:after_one_bar) { finder.candidates.select { |imitation| imitation.unchanged? && imitation.delay == 1 } }

    it "ends the passage and begins another, however much agrees on each side" do
      expect(after_one_bar.map { |imitation| [imitation.leader_index, imitation.length, imitation.match] }).to eq [[0, 7, 1.0], [9, 8, 1.0]]
    end
  end

  context "with four imitated notes" do
    let(:flow) { flow_for(upper: subject_line, lower: "z4|C2 D2|E F D2|C2 E2|F2 D2|C4|]") }

    it "finds nothing at the default minimum" do
      expect(finder.candidates).to be_empty
    end

    it "finds the passage when four notes are asked for" do
      imitation = described_class.new(flow, minimum_notes: 4).imitations.first
      expect([imitation.leader, imitation.length, imitation.real?]).to eq [upper, 4, true]
    end
  end

  context "with a scale in one note value answered by another" do
    let(:flow) { flow_for(upper: "c d e f|g a b c'|d'4|]", lower: "z4|C D E F|G A B c|d4|]") }

    it "finds nothing, whatever the length" do
      expect(described_class.new(flow, minimum_notes: 3).candidates).to be_empty
    end
  end

  context "with a scale that skips once, answered by a plain scale" do
    let(:flow) { flow_for(upper: "c d e f|a b c' d'|e'4|]", lower: "z4|C D E F|G A B c|d4|]") }

    it "finds nothing, since what the follower keeps is one interval in one note value" do
      expect(finder.candidates).to be_empty
    end
  end

  context "with repeated notes in a varied rhythm" do
    let(:flow) { flow_for(upper: "c2 c c|c2 c2|c c c2|c4|]", lower: "z4|G2 G G|G2 G2|G G G2|G4|]") }

    it "reports them once, unchanged" do
      expect(finder.candidates.map(&:changes)).to eq [[]]
    end

    context "when the leader leaves the note once" do
      let(:flow) { flow_for(upper: "c2 c c|c2 d2|d d d2|d4|]", lower: "z4|G2 G G|G2 G2|G G G2|G4|]") }

      it "still reports them once, unchanged" do
        expect(finder.candidates.map(&:changes)).to eq [[]]
      end
    end
  end

  context "with two voices moving together" do
    let(:flow) { flow_for(upper: subject_line, lower: "C2 D2|E F G2|A2 G2|F E D2|C4|]") }

    it "reports no imitation without a delay" do
      expect(described_class.new(flow, minimum_notes: 3).candidates.map(&:delay)).to all(be_positive)
    end

    it "does not report the passage they share" do
      expect(finder.candidates.map(&:length).max).to be < 11
    end
  end

  context "with three voices entering in turn" do
    let(:flow) do
      flow_for(
        upper: "c2 d2|e f g2|a2 g2|f e d2|c4|c4|]",
        middle: "z4|G2 A2|B c d2|e2 d2|c2 B2|c4|]",
        lower: "z4|z4|C2 D2|E F G2|A2 G2|C4|]"
      )
    end
    let(:middle) { flow.voices[1] }
    let(:real_pairs) { finder.candidates.select(&:real?).map { |imitation| [imitation.leader, imitation.follower] } }

    it "finds imitation between every pair" do
      expect(real_pairs).to contain_exactly([upper, middle], [upper, lower], [middle, lower])
    end

    it "keeps one imitation for each passage of a follower, the one that follows soonest" do
      expect(finder.imitations.select { |imitation| imitation.follower.equal?(lower) }.map(&:leader)).to eq [middle]
    end

    it "keeps the rest among the candidates" do
      expect(finder.candidates.length).to be > finder.imitations.length
    end

    it "draws every imitation from the candidates" do
      expect(finder.candidates).to include(*finder.imitations)
    end

    it "orders the imitations by the follower's entry" do
      expect(finder.imitations.map(&:follower_position)).to eq finder.imitations.map(&:follower_position).sort
    end

    it "never reports a voice against itself" do
      expect(finder.candidates.select(&:self_imitation?)).to be_empty
    end
  end

  describe "#imitations" do
    def followed_by_lower
      finder.imitations.select { |imitation| imitation.follower.equal?(lower) && imitation.unchanged? }
    end

    context "when a follower passage matches the leader at more than one place" do
      let(:flow) do
        flow_for(
          upper: "c d e f|d e f g|e f g a|c'2 c'2|c'4|c'4|c'4|]",
          lower: "z4|z4|C D E F|D E F G|E F G A|F G A B|c4|]"
        )
      end

      it "keeps the longest match of each passage, and a match that runs past it" do
        expect(followed_by_lower.map { |imitation| [imitation.follower_index, imitation.length] }).to eq [[0, 12], [4, 12]]
      end

      it "keeps the shorter match that follows sooner among the candidates" do
        nested = finder.candidates.detect { |imitation| imitation.length == 8 && imitation.delay == 1 }
        expect(nested.follower_index).to eq 0
      end
    end

    context "when a shorter match begins before a longer one" do
      let(:flow) do
        flow_for(
          upper: "c d e f|d e f g|e f g a|b2 c'2|c'4|c'4|c'4|]",
          lower: "z4|z4|C D E F|D E F G|E F G A|F G A B|c4|]"
        )
      end

      it "keeps both" do
        expect(followed_by_lower.map { |imitation| [imitation.follower_index, imitation.length] }).to eq [[0, 12], [4, 13]]
      end
    end

    context "when a passage follows one voice unchanged and another upside down" do
      let(:flow) do
        flow_for(
          upper: "c2 d2|e f g2|a2 g2|c4|c4|c4|]",
          middle: "z4|g2 f2|e d c2|B2 c2|g4|c4|]",
          lower: "z4|z4|C2 D2|E F G2|A2 G2|C4|]"
        )
      end

      it "keeps the unchanged one, though the other follows sooner" do
        expect(finder.imitations.select { |imitation| imitation.follower.equal?(lower) }.map(&:leader)).to eq [upper]
      end
    end

    context "when two voices lead together" do
      let(:flow) do
        flow_for(
          upper: "c2 d2|e f g2|a2 g2|c4|c4|]",
          middle: "A2 B2|c d e2|f2 e2|A4|A4|]",
          lower: "z4|C2 D2|E F G2|A2 G2|C4|]"
        )
      end

      it "keeps the earlier voice of the flow as the leader" do
        expect(followed_by_lower.map(&:leader)).to eq [upper]
      end
    end
  end

  describe "#between" do
    context "with one voice against itself" do
      let(:flow) { flow_for(upper: "c d e f|d e f g|e f g a|b2 c'2|]", lower: "C4|G,4|C4|G,2 C2|]") }
      let(:restatement) { described_class.new(flow, minimum_notes: 4).between(upper, upper).max_by(&:length) }

      it "finds where the voice restates itself" do
        expect([restatement.length, restatement.lag, restatement.self_imitation?]).to eq [8, 4, true]
      end

      it "reports the step of the sequence" do
        expect([restatement.transposition.name, restatement.transposition_direction]).to eq ["major second", :ascending]
      end

      it "leaves the voice out of the imitations" do
        expect(described_class.new(flow, minimum_notes: 4).imitations.select(&:self_imitation?)).to be_empty
      end
    end

    context "with a voice of one note" do
      let(:flow) { flow_for(upper: subject_line, lower: "C4|]") }

      it "finds nothing" do
        expect(finder.between(upper, lower)).to eq []
      end
    end
  end

  describe "#line_for" do
    let(:flow) { flow_for(upper: "c2 z d|e4|]", lower: "C4|G,4|]") }

    it "answers the voice's notes as the matcher reads them" do
      expect(finder.line_for(upper).notes.map(&:voice_event)).to eq upper.notes
    end

    it "builds one line per voice" do
      expect(finder.line_for(upper)).to equal finder.line_for(upper)
    end
  end

  describe "validation" do
    let(:flow) { flow_for(upper: subject_line, lower: "C4|]") }

    it "refuses retrograde, naming what is supported" do
      expect { described_class.new(flow, transformations: [:retrograde]) }
        .to raise_error(ArgumentError, "ImitationFinder does not yet support retrograde; supported: none, inversion")
    end

    it "refuses a minimum that leaves no room for variety" do
      expect { described_class.new(flow, minimum_notes: 2) }.to raise_error(ArgumentError, /minimum_notes/)
    end

    it "refuses a duration scale that is not positive" do
      expect { described_class.new(flow, duration_scales: [0]) }.to raise_error(ArgumentError, /duration_scales/)
    end

    it "searches only the transformations and scales asked for" do
      flow = flow_for(upper: subject_line, lower: "z4|g2 f2|e d c2|B2 c2|d2 B2|c4|]")
      expect(described_class.new(flow, transformations: [:none], duration_scales: [1]).candidates.flat_map(&:changes)).to be_empty
    end
  end
end
