require "spec_helper"

describe HeadMusic::Style::Guideline::ChordContext do
  let(:flow) { salzer_schachter_three_part_example("1-83") }
  let(:top) { flow.voices.first }
  let(:bottom) { flow.voices.last }

  def declare(&body)
    guideline = Class.new(HeadMusic::Style::Guideline) do
      include HeadMusic::Style::Guideline::ChordContext

      scope :flow
    end
    stub_const("SomeChordGuideline", guideline).tap { |klass| klass.class_eval(&body) }
  end

  def item(&body)
    HeadMusic::Style::GuideItem.new(declare(&body))
  end

  def bars_marked(assessment)
    assessment.marks.map { |mark| mark.start_position.bar_number }
  end

  describe "the chords" do
    let(:reader) { declare { public :chords, :first_chord, :last_chord, :middle_chords, :progressions } }

    def analysis(flow)
      reader.send(:new, flow.voices.first)
    end

    it "are the moments at which every voice sounds" do
      expect(analysis(flow).chords.length).to eq 9
    end

    it "leave out a moment with a voice silent" do
      resting = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\nV:1\ne|f|g|]\nV:2\nz|A|c|]\nV:3\nC|D|E|]\n")
      expect(analysis(resting).chords.map { |chord| chord.position.bar_number }).to eq [2, 3]
    end

    it "pass over a voice that never sounds" do
      silent = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\nV:1\ne|f|]\nV:2\nz|z|]\nV:3\nC|D|]\n")
      expect(analysis(silent).chords.length).to eq 2
    end

    it "name the first, the last, and those between" do
      reading = analysis(flow)
      expect([reading.first_chord, *reading.middle_chords, reading.last_chord]).to eq reading.chords
    end

    it "pair each chord with the next, and not across a moment with a voice silent" do
      broken = HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\nV:1\ne|f|g|a|]\nV:2\nG|z|c|c|]\nV:3\nC|D|E|F|]\n")
      expect(analysis(broken).progressions.map { |pair| pair.map { |chord| chord.position.bar_number } }).to eq [[3, 4]]
    end
  end

  describe "a mark on two notes of a chord" do
    let(:pair_item) { item { define_method(:marks) { HeadMusic::Style::Mark.for_all(first_chord.upper_notes) } } }

    it "is reported once for the flow" do
      expect(pair_item.assess_flow(flow, :primary, voices: flow.voices).marks.length).to eq 1
    end

    it "is shown to a voice whose note it touches" do
      expect(bars_marked(pair_item.assess(top, :primary))).to eq [1]
    end

    it "is not shown to a voice it does not touch" do
      expect(pair_item.assess(bottom, :primary).marks).to be_empty
    end

    it "does not lower the grade of a voice it does not touch" do
      expect([top, bottom].map { |voice| pair_item.assess(voice, :primary).adherent? }).to eq [false, true]
    end
  end

  describe "a mark on a whole chord" do
    let(:chord_item) { item { define_method(:marks) { mark_chord(last_chord) } } }

    it "is shown to every voice" do
      expect(flow.voices.map { |voice| chord_item.assess(voice, :primary).marks.length }).to eq [1, 1, 1]
    end
  end
end
