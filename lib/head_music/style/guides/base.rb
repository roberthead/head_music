# Module for guides
module HeadMusic::Style::Guides; end

# Base class for style guides: declares guidelines in three tiers and assesses
# a voice against them.
#
# Tier is the list an item is declared in rather than a property of the item,
# because the cores are shared objects -- ContourMelody treats as background
# exactly what DiatonicMelody teaches, and one frozen item cannot carry both.
class HeadMusic::Style::Guides::Base
  TIERS = %i[gate primary secondary].freeze

  class << self
    include HeadMusic::Style::Guides::TieredItems

    # Preconditions: is this voice assessable at all?
    def gate_items(*entries, except: nil) = tier_items(:gate, entries, except)

    # What this guide is about.
    def primary_items(*entries, except: nil) = tier_items(:primary, entries, except)

    # Background craft this guide inherits rather than teaches.
    def secondary_items(*entries, except: nil) = tier_items(:secondary, entries, except)

    # A guide whose lists depend on configuration overrides this with a keyword
    # signature, so an unconfigured use raises rather than grading a voice
    # against nothing at a plausible 1.0.
    def items_by_tier
      @items_by_tier ||= normalize(declarations)
    end

    def assess(voice)
      HeadMusic::Style::GuideAssessment.new(configured, voice)
    end

    # The material GuideAssessment grades, stopping at a failed gate.
    def assess_items(voice)
      HeadMusic::Style::Guides::Assessment.assess_items(voice, configured.items_by_tier)
    end

    def assess_flow(flow, voices: nil)
      HeadMusic::Style::FlowAssessment.new(configured, flow, voices: voices)
    end

    def assess_flow_items(flow, voices:)
      HeadMusic::Style::Guides::Assessment.assess_flow_items(flow, configured.items_by_tier, voices: voices)
    end

    # Rejected here rather than at the first assessment, where Ruby's bare
    # "unknown keyword" would name neither the guide nor what it does take.
    def with(**options)
      reject_unknown_options(options)
      raise ArgumentError, unconfigured_message unless (required_options - options.keys).empty?

      HeadMusic::Style::Guides::Configured.new(self, canonical_options(**options))
    end

    # Names the registered alternative where a guide has one.
    def unconfigured_message
      "#{name} requires configuration. Use #{name}.with(#{required_options.map { |option| "#{option}: ..." }.join(", ")})."
    end

    def key
      HeadMusic::Utilities::Case.to_snake_case(name.split("::").last)
    end

    # An open enum: :melody or :harmony today, declared on the marker bases.
    def category
      nil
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
      HeadMusic::Style::Guide.display_name_for(key)
    end

    def instruction
      HeadMusic::Style::Guide.instruction_for(key)
    end

    protected

    def normalize(tiers)
      resolved = TIERS.to_h { |tier| [tier, wrap_list(tiers[tier])] }.freeze
      # ArgumentError, not NotImplementedError: the latter is a ScriptError and
      # so escapes an ordinary rescue.
      if resolved.values.all?(&:empty?)
        raise ArgumentError, "#{name} declares no guide items"
      end

      # A guide that is all background has no subject, and grading it 1.0 in
      # silence is the "nothing to find fault in" confusion.
      #
      # A gate-only guide is caught by the same check, deliberately and with no
      # exemption: a guide that only decides whether a voice is assessable has
      # nothing to grade it against, and an exemption would leave two spellings
      # of "this guide teaches nothing" -- one that raises and one that quietly
      # returns 1.0.
      #
      # The declared items are named because the class name is not enough: the
      # six contour guides are one class configured six ways.
      if resolved[:primary].empty?
        raise ArgumentError,
          "#{name} declares no primary guide items, so it teaches nothing: " \
          "#{resolved.reject { |_tier, items| items.empty? }.transform_values { |items| items.map(&:inspect) }.inspect}"
      end

      reject_duplicates(resolved)
      reject_conflicting_settings(resolved)
      resolved
    end

    private

    # The class itself, once it is known to have tiers without being configured.
    def configured
      return self if required_options.empty?

      raise ArgumentError, unconfigured_message
    end

    # A guide overrides this to store its options in one form, so that equal
    # configurations make equal guides.
    def canonical_options(**options) = options

    def reject_unknown_options(options)
      unknown = options.keys - option_names
      return if unknown.empty?

      if option_names.empty?
        raise ArgumentError, "#{name} takes no configuration, so it cannot be given: #{unknown.join(", ")}"
      end

      raise ArgumentError, "#{name} does not take #{unknown.join(", ")}. It takes: #{option_names.join(", ")}"
    end

    def option_names = keywords(:key, :keyreq)

    def required_options = keywords(:keyreq)

    def keywords(*kinds)
      method(:items_by_tier).parameters.filter_map { |kind, name| name if kinds.include?(kind) }
    end

    def tier_items(tier, entries, except)
      return items_by_tier[tier] if entries.empty? && except.nil?

      declarations[tier] = [*declarations[tier], *wrap_list(entries, except)]
      nil
    end

    # Never inherited: a subclass that omits a list gets an empty one.
    def declarations
      @declarations ||= {}
    end

    # except: applies to the entries of the call carrying it, not the tier:
    # DiatonicMelody drops a core item and then declares its own configured one.
    def wrap_list(entries, excluded = nil)
      items = Array(entries).compact.map { |entry| HeadMusic::Style::GuideItem.wrap(entry) }
      return items.freeze if excluded.nil?

      items.reject { |item| Array(excluded).include?(item.guideline) }.freeze
    end

    # MinimumNotes as a gate and again as a stylistic minimum asks two
    # questions; the same configuration in two tiers is double-counting.
    def reject_duplicates(resolved)
      duplicated = resolved.values.flatten.tally.select { |_item, count| count > 1 }.keys
      return if duplicated.empty?

      raise ArgumentError,
        "#{name} declares the same guideline and configuration in more than one tier: " \
        "#{duplicated.map(&:inspect).join(", ")}"
    end

    # A gate and a rubric item ask one guideline two questions. Two rubric
    # items ask the same one twice, and both would be graded.
    def reject_conflicting_settings(resolved)
      conflicts = resolved.values_at(:primary, :secondary).flatten.group_by(&:guideline).values.select { |items| items.size > 1 }
      return if conflicts.empty?

      raise ArgumentError,
        "#{name} grades one guideline at more than one setting: " \
        "#{conflicts.map { |items| items.map(&:inspect).join(" and ") }.join(", ")}"
    end
  end
end
