require "spec_helper"

# "Too many consecutive appearances of a pattern in a sequence make for a
# monotonous and over-obvious effect. As a rule, three may be considered a
# safe limit" (Kent Kennan, Counterpoint: Based on Eighteenth-Century
# Practice, 3rd ed., p. 16). The appearances include the model.
describe HeadMusic::Style::Guidelines::AvoidOverlongSequences do
  def voices_of(*lines)
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\n" + lines.each_with_index.map { |line, index| "V:v#{index}\n#{line}\n" }.join).voices
  end

  def found_in(line)
    assess(described_class, voices_of(line).first)
  end

  def spans(assessment)
    assessment.marks.map(&:to_s)
  end

  let(:penalty) { HeadMusic::PENALTY_FACTOR }

  it "accepts three statements" do
    expect(found_in("c e d c|d f e d|e g f e|c'4|]")).to be_adherent
  end

  context "with four statements" do
    let(:found) { found_in("c e d c|d f e d|e g f e|f a g f|c'4|]") }

    it "marks the fourth" do
      expect(spans(found)).to eq ["4:1:000 to 5:1:000"]
    end

    it "costs one penalty factor" do
      expect(found.fitness).to eq penalty
    end

    it "says to break off after three" do
      expect(found.message).to start_with("Break off the sequence after three statements")
    end

    it "accepts them under a limit of four" do
      voice = voices_of("c e d c|d f e d|e g f e|f a g f|c'4|]").first
      expect(described_class.with(limit: 4).assess(voice, :secondary)).to be_adherent
    end
  end

  context "with a limit of two" do
    let(:found) { described_class.with(limit: 2).assess(voices_of("c e d c|d f e d|e g f e|c'4|]").first, :secondary) }

    it "marks the third statement and names the limit" do
      expect([spans(found), found.message]).to eq [
        ["3:1:000 to 4:1:000"], "Break off the sequence after two statements: a pattern heard once more in a row turns mechanical."
      ]
    end
  end

  [1, 2.5, "3", nil].each do |limit|
    it "refuses a limit of #{limit.inspect}" do
      expect { described_class.with(limit: limit) }.to raise_error(ArgumentError, "limit: must be an Integer of at least 2")
    end
  end

  it "states the limit in its instruction" do
    expect([described_class.with.instruction, described_class.with(limit: 4).instruction]).to eq [
      "State the pattern of a sequence no more than three times in a row.",
      "State the pattern of a sequence no more than four times in a row."
    ]
  end

  context "with five statements" do
    let(:found) { found_in("c e d c|d f e d|e g f e|f a g f|g b a g|c'4|]") }

    it "marks the fourth and the fifth" do
      expect(spans(found)).to eq ["4:1:000 to 5:1:000", "5:1:000 to 6:1:000"]
    end

    it "costs a penalty factor for each" do
      expect(found.fitness).to be_within(1e-12).of(penalty**2)
    end
  end

  context "with six bars that restate one bar" do
    it "marks three statements, where a reading by two bars would mark none" do
      expect(spans(found_in("c e d c|d f e d|e g f e|f a g f|g b a g|a c' b a|g4|]")).length).to eq 3
    end
  end

  context "with a fourth statement cut short" do
    it "marks what there is of it" do
      expect(spans(found_in("c e d c|d f e d|e g f e|f a c'2|c'4|]"))).to eq ["4:1:000 to 4:3:000"]
    end
  end

  context "with the other voice's overlong sequence" do
    let(:voices) { voices_of("c e d c|d f e d|e g f e|f a g f|c'4|]", "C4|D4|E4|F4|C4|]") }

    it "marks the voice that carries it" do
      expect(assess(described_class, voices.first)).not_to be_adherent
    end

    it "leaves the other voice alone" do
      expect(assess(described_class, voices.last)).to be_adherent
    end
  end

  # Bach passes the limit in bars 3 to 4. The guideline discounts and
  # nothing more.
  context "with Bach's Invention No. 1" do
    let(:flow) do
      path = File.expand_path("../../../fixtures/notation/music_xml/bach_invention_01.head_music.musicxml", __dir__)
      HeadMusic::Notation::MusicXML.parse(File.read(path))
    end
    let(:upper) { flow.voices.min_by { |voice| voice.notes.first.position } }

    it "marks the fourth statement of the upper voice's sequence" do
      expect(spans(assess(described_class, upper))).to eq ["4:3:240 to 5:1:480"]
    end
  end
end
