# Module for guides
module HeadMusic::Style::Guides; end

# A guide class paired with configuration. Stands in for a guide class
# wherever one is expected by answering assess(voice) and assess_items(voice).
class HeadMusic::Style::Guides::Configured
  include HeadMusic::ValueEquality
  include HeadMusic::Style::Guides::TieredItems

  attr_reader :guide_class, :options

  # Strengths too: an item is equal to itself at another strength, so two
  # lessons that weigh a guideline differently would hold equal options.
  value_equality :guide_class, :options, :strengths

  def initialize(guide_class, options)
    @guide_class = guide_class
    @options = options.transform_values { |value| copied(value) }.freeze
    guide_items # Resolve now, so a bad configuration raises here rather than mid-grading.
  end

  def assess(voice)
    HeadMusic::Style::GuideAssessment.new(self, voice)
  end

  def assess_items(voice)
    HeadMusic::Style::Guides::Assessment.assess_items(voice, items_by_tier)
  end

  def assess_flow(flow, voices: nil)
    HeadMusic::Style::FlowAssessment.new(self, flow, voices: voices)
  end

  def assess_flow_items(flow, voices:)
    HeadMusic::Style::Guides::Assessment.assess_flow_items(flow, items_by_tier, voices: voices)
  end

  def items_by_tier
    @items_by_tier ||= guide_class.items_by_tier(**options)
  end

  # Through the guide class, so layering revalidates: .with(contour: :spiral)
  # on an already-configured guide still raises.
  def with(**more)
    guide_class.with(**options.merge(more))
  end

  # Reverse lookup, not derivation: an ad-hoc configuration has no key rather
  # than claiming one that resolves to a different configuration.
  def key
    HeadMusic::Style::Guide.key_for(self)
  end

  def category
    guide_class.category
  end

  def composite?
    false
  end

  # The guide-side twin of GuideAssessment#assessments: one category, so a
  # registry sweep can ask every entry the same question.
  def categories
    [category].compact
  end

  def display_name
    display_key ? HeadMusic::Style::Guide.display_name_for(display_key) : guide_class.display_name
  end

  # A configuration that holds no registered one borrows the instruction of
  # the guide it configures.
  def instruction
    display_key ? HeadMusic::Style::Guide.instruction_for(display_key) : guide_class.instruction
  end

  def name
    guide_class.name
  end
  alias_method :to_s, :name

  def inspect
    "#{guide_class.name}.with(#{options.inspect})"
  end

  private

  def strengths
    guide_items.map(&:strength)
  end

  def display_key
    key || held_key
  end

  # Named from the options and not from how the guide was built, so equal
  # guides have one name. A guide that holds two registered configurations,
  # as one asked for both imitation and a sequence does, is named for neither.
  def held_key
    held = HeadMusic::Style::Guide::REGISTRY.select { |_key, guide| holds_configuration?(guide) }.keys
    held.first if held.one?
  end

  def holds_configuration?(guide)
    guide.is_a?(self.class) && guide.guide_class == guide_class &&
      guide.options.all? { |name, value| options.key?(name) && holds_setting?(options[name], value) }
  end

  # A Hash of settings may take more settings and still ask for what it did.
  def holds_setting?(value, registered)
    return value == registered unless registered.is_a?(Hash) && value.is_a?(Hash)

    registered.all? { |name, setting| value.key?(name) && holds_setting?(value[name], setting) }
  end

  # The caller keeps the Hash or Array it passed, and changing it afterwards
  # must not change a guide that may be a registry entry. Containers only: a
  # value inside one can be a rudiment, and those memoize lazily.
  def copied(value)
    case value
    when Hash then value.transform_values { |nested| copied(nested) }.freeze
    when Array then value.map { |nested| copied(nested) }.freeze
    else value
    end
  end
end
