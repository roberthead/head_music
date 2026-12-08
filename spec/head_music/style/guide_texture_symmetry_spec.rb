require "spec_helper"

# Held over every published two-voice example here, and over the fifteen Bach
# inventions in the three files beside this one.
describe HeadMusic::Style::Guide do
  include_context "with texture symmetry"

  # BarCount joins a guide only when the guide is given a length.
  it "covers every texture and flow guideline but BarCount" do
    guidelines = HeadMusic::Style::Guidelines
    scoped = guidelines.constants.map { |name| guidelines.const_get(name) }
      .select { |constant| constant.is_a?(Class) && constant < HeadMusic::Style::Guideline && constant.scope != :voice }

    expect(texture_symmetry_items.map(&:guideline).uniq).to match_array(scoped - [guidelines::BarCount])
  end

  # A cantus firmus example's second voice is empty, so it is no pair.
  GuideGrading::PUBLISHED_SOURCES.grep_v(/cantus_firmus/).each do |source|
    it "gives the same marks from either voice of #{source}" do
      flows = Array(send(source)).map(&:flow)

      expect(flows.map { |flow| flow.voices.count { |voice| voice.notes.any? } }.uniq).to eq [2]
      flows.each { |flow| expect_texture_symmetry(flow) }
    end
  end
end
