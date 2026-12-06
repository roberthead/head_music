require "spec_helper"

describe HeadMusic::Notation::MusicXML::DirectionWriter do
  subject(:writer) { described_class.new(plan) }

  let(:plan) { HeadMusic::Notation::MusicXML::RenderPlan.new(flow) }

  def written(lines)
    HeadMusic::Notation::MusicXML::NestedLines.indent(lines).map(&:strip)
  end

  def dynamics_written(lines)
    written(lines).grep(/<dynamics>/).map { |line| line[%r{<dynamics><(\w+)/>}, 1] }
  end

  def offset_in(lines)
    written(lines).grep(/<offset>/).map { |line| line[/<offset>(\d+)</, 1].to_i }
  end

  def slot(kind, voice, bar_number, segment = nil)
    HeadMusic::Notation::MusicXML::DirectionPlan::Slot.new(kind, voice.part, voice, bar_number, segment)
  end

  def part_slot(part, bar_number)
    plan.direction_plan(part).bar(bar_number).part_slot
  end

  describe "#slot_lines for a part slot" do
    let(:flow) do
      flow = HeadMusic::Content::Flow.new(name: "Part Dynamics", meter: "4/4")
      flow.add_voice.place("1:1", :whole, "C4")
      flow.parts.first.place_dynamic("1:1", :p)
      flow.parts.first.place_dynamic("1:3", :f)
      flow
    end

    it "writes a direction for each dynamic event in the bar" do
      expect(dynamics_written(writer.slot_lines(part_slot(flow.parts.first, 1)))).to eq %w[p f]
    end

    it "omits the offset for a dynamic at the bar's own start" do
      lines = writer.slot_lines(part_slot(flow.parts.first, 1))
      expect(offset_in(lines)).to eq [2 * plan.divisions]
    end

    it "gives a mid-bar dynamic an offset from the bar's own start" do
      lines = writer.slot_lines(part_slot(flow.parts.first, 1))
      expect(written(lines).grep(/<offset>/).length).to eq 1
    end

    it "writes neither a voice nor a staff on a part event" do
      lines = writer.slot_lines(part_slot(flow.parts.first, 1))
      expect(written(lines).grep(%r{<voice>|<staff>})).to be_empty
    end

    it "writes nothing for a bar with no part dynamic" do
      flow.add_voice.place("2:1", :whole, "D4")
      expect(writer.slot_lines(part_slot(flow.parts.first, 2))).to eq []
    end
  end

  describe "#slot_lines for a segment slot" do
    let(:voice) { flow.voices.first }
    let(:segment) { plan.segments_by_bar(voice)[1].first }

    context "with a dynamic exactly at the segment's own start" do
      let(:flow) do
        flow = HeadMusic::Content::Flow.new(name: "On the Beat", meter: "4/4")
        voice = flow.add_voice
        voice.place("1:1", :whole, "C4")
        voice.place_dynamic("1:1", :p)
        flow
      end

      it "writes the dynamic with no offset" do
        lines = writer.slot_lines(slot(:segment, voice, 1, segment))
        expect([dynamics_written(lines), offset_in(lines)]).to eq [%w[p], []]
      end
    end

    context "with a dynamic under a held note" do
      let(:flow) do
        flow = HeadMusic::Content::Flow.new(name: "Held", meter: "4/4")
        voice = flow.add_voice
        voice.place("1:1", :whole, "C4")
        voice.place_dynamic("1:3", :f)
        flow
      end

      it "offsets the dynamic from the note's own start" do
        lines = writer.slot_lines(slot(:segment, voice, 1, segment))
        expect(offset_in(lines)).to eq [2 * plan.divisions]
      end
    end

    context "with a dynamic under a rest" do
      let(:flow) do
        flow = HeadMusic::Content::Flow.new(name: "Silent", meter: "4/4")
        voice = flow.add_voice
        voice.place("1:1", :whole)
        voice.place_dynamic("1:1", :mf)
        flow
      end

      it "still writes the dynamic on the rest's segment" do
        expect(dynamics_written(writer.slot_lines(slot(:segment, voice, 1, segment)))).to eq %w[mf]
      end
    end

    context "with too few divisions for the dynamic's offset" do
      let(:flow) do
        flow = HeadMusic::Content::Flow.new(name: "Coarse", meter: "4/4")
        voice = flow.add_voice
        voice.place("1:1", :whole, "C4")
        voice.place_dynamic("1:1:480", :p)
        flow
      end

      it "raises naming the mark" do
        allow(plan).to receive(:divisions).and_return(1)
        expect { writer.slot_lines(slot(:segment, voice, 1, segment)) }
          .to raise_error(HeadMusic::Notation::MusicXML::RenderError, /offset of the dynamic p at 1:1:480/)
      end
    end

    context "with too few divisions for a hairpin start's offset" do
      let(:flow) do
        flow = HeadMusic::Content::Flow.new(name: "Coarse Hairpins", meter: "4/4")
        voice = flow.add_voice
        voice.place("1:1", :whole, "C4")
        voice.add_span(:crescendo, from: "1:1:480", to: "1:3")
        flow
      end

      it "raises naming the start" do
        allow(plan).to receive(:divisions).and_return(1)
        expect { writer.slot_lines(slot(:segment, voice, 1, segment)) }
          .to raise_error(HeadMusic::Notation::MusicXML::RenderError, /offset of the crescendo start at 1:1:480/)
      end
    end

    context "with too few divisions for a hairpin end's offset" do
      let(:flow) do
        flow = HeadMusic::Content::Flow.new(name: "Coarse End", meter: "4/4")
        voice = flow.add_voice
        voice.place("1:1", :whole, "C4")
        voice.add_span(:diminuendo, from: "1:3", to: "1:3:480")
        flow
      end

      it "raises naming the end" do
        allow(plan).to receive(:divisions).and_return(1)
        expect { writer.slot_lines(slot(:segment, voice, 1, segment)) }
          .to raise_error(HeadMusic::Notation::MusicXML::RenderError, /offset of the diminuendo end at 1:3:480 in 1 divisions/)
      end
    end

    context "with voice and staff numbers" do
      let(:flow) do
        flow = HeadMusic::Content::Flow.new(name: "Numbered", meter: "4/4")
        voice = flow.add_voice
        voice.place("1:1", :whole, "C4")
        voice.place_dynamic("1:1", :p)
        flow
      end

      it "writes the given voice and staff numbers" do
        lines = writer.slot_lines(slot(:segment, voice, 1, segment), voice_number: 2, staff_number: 1)
        expect(written(lines)).to include("<voice>2</voice>", "<staff>1</staff>")
      end
    end

    context "with a note split across a bar line" do
      let(:flow) do
        flow = HeadMusic::Content::Flow.new(name: "Split", meter: "4/4")
        voice = flow.add_voice
        voice.place("1:4", :half, "C4")
        voice.place_dynamic("2:1", :f)
        flow
      end

      it "puts the second bar's dynamic on the second bar's segment, not the first's" do
        first_segment = plan.segments_by_bar(voice)[1].first
        second_segment = plan.segments_by_bar(voice)[2].first
        expect([writer.slot_lines(slot(:segment, voice, 1, first_segment)), dynamics_written(writer.slot_lines(slot(:segment, voice, 2, second_segment)))])
          .to eq [[], %w[f]]
      end
    end
  end

  describe "#slot_lines for a trailing slot" do
    let(:flow) do
      flow = HeadMusic::Notation::ABC.parse("X:1\nL:1/4\nM:4/4\nK:C\nC D|\n")
      flow.voices.first.place_dynamic("1:3", :f)
      flow.voices.first.place_dynamic("1:4", :p)
      flow
    end

    it "offsets each dynamic after the voice's last note from where the voice ends" do
      lines = writer.slot_lines(slot(:trailing, flow.voices.first, 1))
      expect([dynamics_written(lines), offset_in(lines)]).to eq [%w[f p], [plan.divisions]]
    end

    it "writes nothing for a dynamic under the last note" do
      flow = HeadMusic::Notation::ABC.parse("X:1\nL:1/4\nM:4/4\nK:C\nC D2|\n")
      flow.voices.first.place_dynamic("1:3", :f)
      expect(described_class.new(HeadMusic::Notation::MusicXML::RenderPlan.new(flow)).slot_lines(slot(:trailing, flow.voices.first, 1))).to eq []
    end
  end

  describe "#slot_lines for a whole-measure rest slot" do
    let(:flow) do
      flow = HeadMusic::Content::Flow.new(name: "Silent Bar", meter: "4/4")
      soprano = flow.add_voice(role: "Soprano")
      bass = flow.add_voice(role: "Bass")
      soprano.place("1:1", :whole, "E5")
      soprano.place("2:1", :whole, "D5")
      bass.place("1:1", :whole, "C3")
      bass.place_dynamic("2:3", :mp)
      flow
    end

    it "offsets a dynamic in a bar the voice has no notes in from the bar's own start" do
      bass = flow.voices.last
      expect(offset_in(writer.slot_lines(slot(:whole_measure_rest, bass, 2)))).to eq [2 * plan.divisions]
    end
  end
end
