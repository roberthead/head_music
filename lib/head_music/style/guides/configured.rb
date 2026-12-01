# Module for guides
module HeadMusic::Style::Guides; end

# A guide class paired with configuration. Stands in for a guide class
# wherever one is expected by answering assess(voice) and assess_items(voice).
class HeadMusic::Style::Guides::Configured
  include HeadMusic::ValueEquality
  include HeadMusic::Style::Guides::TieredItems

  attr_reader :guide_class, :options, :configured_from

  value_equality :guide_class, :options

  # configured_from is the registered key a further configuration started
  # from, kept for its display name and instruction only.
  def initialize(guide_class, options, configured_from: nil)
    @guide_class = guide_class
    @options = options.transform_values { |value| copied(value) }.freeze
    @configured_from = configured_from
    guide_items # Resolve now, so a bad configuration raises here rather than mid-grading.
  end

  def assess(voice)
    HeadMusic::Style::GuideAssessment.new(self, voice)
  end

  def assess_items(voice)
    HeadMusic::Style::Guides::Assessment.assess_items(voice, items_by_tier)
  end

  def items_by_tier
    @items_by_tier ||= guide_class.items_by_tier(**options)
  end

  # Through the guide class, so layering revalidates: .with(contour: :spiral)
  # on an already-configured guide still raises.
  def with(**more)
    layered = guide_class.with(**options.merge(more))
    self.class.new(guide_class, layered.options, configured_from: display_key)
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

  # A configuration that began from no registered key borrows the instruction
  # of the guide it configures.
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

  def display_key
    key || configured_from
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
