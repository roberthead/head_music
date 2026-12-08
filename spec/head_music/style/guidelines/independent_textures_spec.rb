require "spec_helper"

describe HeadMusic::Style::Guidelines::IndependentTextures do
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

  def marked_bars(voice, **config)
    assess(described_class, voice, **config).marks.map { |mark| mark.start_position.bar_number }.uniq
  end

  def marked_notes(voice)
    assess(described_class, voice).marks.map do |mark|
      mark.voice_events.map { |event| [flow.voices.index(event.voice), event.position.code] }.sort
    end
  end

  it { expect(described_class).to be_texture }

  context "with both voices in quarters for three bars" do
    let(:upper) { "e f g a|g f e d|c d e f|e4|]" }
    let(:lower) { "C D E F|G F E D|C B, A, B,|C4|]" }

    it "marks the run in each voice" do
      expect([marked_bars(flow.voices.first), marked_bars(flow.voices.last)]).to eq [[1, 2, 3], [1, 2, 3]]
    end

    it "marks the notes of both voices in each bar" do
      expect(marked_notes(flow.voices.first).map { |notes| notes.map(&:first).tally }).to all(eq({0 => 4, 1 => 4}))
    end

    it "marks the same notes from either voice" do
      expect(marked_notes(flow.voices.first)).to eq marked_notes(flow.voices.last)
    end

    it "accepts the run under a longer maximum" do
      expect(marked_bars(flow.voices.first, maximum_run: 3)).to be_empty
    end
  end

  context "with a rest within a bar of quarters" do
    let(:upper) { "e f g a|g z e d|c d e f|e4|]" }
    let(:lower) { "C D E F|G F E D|C B, A, B,|C4|]" }

    it "still counts the bar's texture by its notes" do
      expect(marked_bars(flow.voices.first)).to eq [1, 2, 3]
    end
  end

  context "with a silent bar in the run" do
    let(:upper) { "e f g a|z4|c d e f|g f e d|c4|]" }
    let(:lower) { "C D E F|G F E D|C B, A, B,|C D E F|C4|]" }

    it "ends the run at the silence" do
      expect(marked_bars(flow.voices.first)).to be_empty
    end
  end

  context "with both voices in ligatures, each half tied over the barline" do
    let(:upper) { "e2 g2-|g2 f2-|f2 e2-|e2 d2|e4|]" }
    let(:lower) { "C2 E2-|E2 D2-|D2 C2-|C2 B,2|C4|]" }

    it "marks the run of ligature bars" do
      expect(marked_bars(flow.voices.first)).to eq [2, 3, 4]
    end
  end

  context "with voices that end in different bars" do
    let(:upper) { "e f g a|g f e d|c d e f|g f e d|c4|]" }
    let(:lower) { "C D E F|G F E D|C B, A, B,|C D E F|]" }

    it "does not count the bar in which either voice ends" do
      expect([marked_bars(flow.voices.first), marked_bars(flow.voices.last)]).to eq [[1, 2, 3], [1, 2, 3]]
    end
  end

  context "with a silent companion" do
    let(:upper) { "e f g a|g f e d|c d e f|e4|]" }
    let(:lower) { "z4|z4|z4|z4|]" }

    it "marks nothing" do
      expect(marked_bars(flow.voices.first)).to be_empty
    end
  end

  context "with both voices in quarters for two bars" do
    let(:upper) { "e f g a|g f e d|c4|e4|]" }
    let(:lower) { "C D E F|G F E D|E4|C4|]" }

    it "marks nothing" do
      expect(marked_bars(flow.voices.first)).to be_empty
    end
  end

  context "with quarters against whole notes for many bars" do
    let(:upper) { "e f g a|g f e d|c d e f|g f e d|c4|]" }
    let(:lower) { "C4|G,4|A,4|B,4|C4|]" }

    it "marks nothing, since each voice may keep its own texture" do
      expect(marked_bars(flow.voices.first)).to be_empty
    end
  end

  context "with a different shared texture in each bar" do
    let(:upper) { "e f g a|g2 f2|e4|g f e d|c4|]" }
    let(:lower) { "C D E F|G,2 A,2|C4|G, A, B, G,|C4|]" }

    it "marks nothing" do
      expect(marked_bars(flow.voices.first)).to be_empty
    end
  end

  context "with no other voice" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nc d e f|g a b c'|d' c' b a|g4|]\n") }

    it "marks nothing" do
      expect(marked_bars(flow.voices.first)).to be_empty
    end
  end
end
