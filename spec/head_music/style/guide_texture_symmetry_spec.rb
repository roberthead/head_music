require "spec_helper"

# A texture-level guideline is analysed once for each pair of voices, so it
# must find the same faults whichever voice of the pair asks. Held over the
# fifteen Bach inventions and every published two-voice example.
describe HeadMusic::Style::Guide do
  fixtures = File.expand_path("../../fixtures/notation", __dir__)
  inventions = (1..15).to_h do |number|
    path = (number == 1) ?
      File.join(fixtures, "music_xml", "bach_invention_01.head_music.musicxml") :
      File.join(fixtures, "kern", format("bach_invention_%02d.krn", number))
    [number, path]
  end

  # Every texture item a registered guide declares, and each texture
  # guideline as it stands unconfigured.
  let(:texture_items) do
    declared = described_class::ALL.flat_map(&:guide_items).select { |item| item.guideline.texture? }
    unconfigured = HeadMusic::Style::Guidelines.constants.map { |name| HeadMusic::Style::Guidelines.const_get(name) }
      .select { |constant| constant.is_a?(Class) && constant < HeadMusic::Style::Guideline && constant.texture? }
      .map { |guideline| HeadMusic::Style::GuideItem.new(guideline) }
    (declared + unconfigured).uniq
  end

  def marked(item, voice)
    item.assess(voice, :primary).marks.map { |mark| [mark.start_position.to_s, mark.end_position.to_s, mark.voice_events.to_set] }
  end

  def expect_symmetry(flow)
    upper, lower = flow.voices
    aggregate_failures do
      texture_items.each do |item|
        expect(marked(item, lower)).to match_array(marked(item, upper)), "#{item.inspect} differs by voice"
      end
    end
  end

  it "covers every texture guideline" do
    expect(texture_items.map(&:guideline).uniq.length).to eq 14
  end

  inventions.each do |number, path|
    it "gives the same marks from either voice of invention No. #{number}" do
      flow = path.end_with?(".krn") ? HeadMusic::Notation::Kern.parse(File.read(path)) : HeadMusic::Notation::MusicXML.parse(File.read(path))

      expect(flow.voices.length).to eq 2
      expect_symmetry(flow)
    end
  end

  # A cantus firmus example's second voice is empty, so it is no pair.
  GuideGrading::PUBLISHED_SOURCES.grep_v(/cantus_firmus/).each do |source|
    it "gives the same marks from either voice of #{source}" do
      flows = Array(send(source)).map(&:flow)

      expect(flows.map { |flow| flow.voices.count { |voice| voice.notes.any? } }.uniq).to eq [2]
      flows.each { |flow| expect_symmetry(flow) }
    end
  end
end
