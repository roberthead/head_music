# A texture-level guideline is analysed once for each pair of voices and a
# flow-level one once for the flow, so each must find the same faults
# whichever voice asks. A guideline that reads chords shows a voice the marks
# that touch its notes, so each voice must be shown exactly those of the
# flow's marks. The inventions
# are spread over several spec files so the parallel runner can share them out.
RSpec.shared_context "with texture symmetry" do
  # Every texture or flow item a registered guide declares, and each texture
  # guideline as it stands unconfigured.
  let(:texture_symmetry_items) do
    declared = HeadMusic::Style::Guide::ALL.flat_map(&:guide_items).reject { |item| item.guideline.scope == :voice }
    unconfigured = HeadMusic::Style::Guidelines.constants.map { |name| HeadMusic::Style::Guidelines.const_get(name) }
      .select { |constant| constant.is_a?(Class) && constant < HeadMusic::Style::Guideline && constant.texture? }
      .map { |guideline| HeadMusic::Style::GuideItem.new(guideline) }
    (declared + unconfigured).uniq
  end

  def texture_symmetry_signature(marks)
    marks.map { |mark| [mark.start_position.to_s, mark.end_position.to_s, mark.voice_events.to_set] }
  end

  def texture_symmetry_marks(item, voice)
    texture_symmetry_signature(item.assess(voice, :primary).marks)
  end

  def chord_reader?(item)
    item.guideline.include?(HeadMusic::Style::Guideline::ChordContext)
  end

  def expect_each_voice_shown_its_marks(item, flow)
    flow_marks = item.assess_flow(flow, :primary, voices: flow.voices).marks
    flow.voices.each do |voice|
      touching = flow_marks.select { |mark| mark.voice_events.any? { |event| event.voice.equal?(voice) } }
      expect(texture_symmetry_marks(item, voice))
        .to match_array(texture_symmetry_signature(touching)), "#{item.inspect} shows a voice other marks than touch it"
    end
  end

  def texture_symmetry_invention(number)
    fixtures = File.expand_path("../fixtures/notation", __dir__)
    return HeadMusic::Notation::MusicXML.parse(File.read(File.join(fixtures, "music_xml", "bach_invention_01.head_music.musicxml"))) if number == 1

    HeadMusic::Notation::Kern.parse(File.read(File.join(fixtures, "kern", format("bach_invention_%02d.krn", number))))
  end

  def expect_texture_symmetry(flow)
    upper, lower = flow.voices
    aggregate_failures do
      texture_symmetry_items.each do |item|
        next expect_each_voice_shown_its_marks(item, flow) if chord_reader?(item)

        expect(texture_symmetry_marks(item, lower)).to match_array(texture_symmetry_marks(item, upper)), "#{item.inspect} differs by voice"
      end
    end
  end
end

RSpec.shared_examples "texture symmetry over the Bach inventions" do |numbers|
  include_context "with texture symmetry"

  numbers.each do |number|
    it "gives the same marks from either voice of invention No. #{number}" do
      flow = texture_symmetry_invention(number)

      expect(flow.voices.length).to eq 2
      expect_texture_symmetry(flow)
    end
  end
end
