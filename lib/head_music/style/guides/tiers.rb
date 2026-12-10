# Module for guides
module HeadMusic::Style::Guides; end

# The entries a guide declares, wrapped as items tier by tier and refused,
# naming the guide, when they could not be graded honestly.
class HeadMusic::Style::Guides::Tiers
  NAMES = %i[gate primary secondary].freeze

  def self.resolve(guide_name, declared)
    new(guide_name, declared).to_h
  end

  # excluded applies to the entries of the call carrying it, not the tier:
  # DiatonicMelody drops a core item and then declares its own configured one.
  def self.wrap(entries, excluded = nil)
    items = Array(entries).compact.map { |entry| HeadMusic::Style::GuideItem.wrap(entry) }
    return items.freeze if excluded.nil?

    items.reject { |item| Array(excluded).include?(item.guideline) }.freeze
  end

  def initialize(guide_name, declared)
    @guide_name = guide_name
    @items = NAMES.to_h { |tier| [tier, self.class.wrap(declared[tier])] }.freeze
  end

  def to_h
    reject_empty
    reject_background_only
    reject_duplicates
    reject_conflicting_settings
    items
  end

  private

  attr_reader :guide_name, :items

  # ArgumentError, not NotImplementedError: the latter is a ScriptError and so
  # escapes an ordinary rescue.
  def reject_empty
    raise ArgumentError, "#{guide_name} declares no guide items" if items.values.all?(&:empty?)
  end

  # A guide that is all background has no subject, and grading it 1.0 in
  # silence is the "nothing to find fault in" confusion.
  #
  # A gate-only guide is caught by the same check, deliberately and with no
  # exemption: a guide that only decides whether a voice is assessable has
  # nothing to grade it against, and an exemption would leave two spellings of
  # "this guide teaches nothing" -- one that raises and one that quietly
  # returns 1.0.
  #
  # The declared items are named because the class name is not enough: the six
  # contour guides are one class configured six ways.
  def reject_background_only
    return if items[:primary].any?

    declared = items.reject { |_tier, list| list.empty? }.transform_values { |list| list.map(&:inspect) }
    raise ArgumentError, "#{guide_name} declares no primary guide items, so it teaches nothing: #{declared.inspect}"
  end

  # MinimumNotes as a gate and again as a stylistic minimum asks two
  # questions; the same configuration twice is double-counting.
  def reject_duplicates
    duplicated = items.values.flatten.tally.select { |_item, count| count > 1 }.keys
    return if duplicated.empty?

    raise ArgumentError,
      "#{guide_name} declares the same guideline and configuration more than once: " \
      "#{duplicated.map(&:inspect).join(", ")}"
  end

  # A gate and a rubric item ask one guideline two questions. Two rubric items
  # ask the same one twice, and both would be graded.
  def reject_conflicting_settings
    rubric = items[:primary] + items[:secondary]
    conflicts = rubric.group_by(&:guideline).values.select { |settings| settings.size > 1 }
    return if conflicts.empty?

    raise ArgumentError,
      "#{guide_name} grades one guideline at more than one setting: " \
      "#{conflicts.map { |settings| settings.map(&:inspect).join(" and ") }.join(", ")}"
  end
end
