# Module for guides
module HeadMusic::Style::Guides; end

# Base class for style guides: declares guidelines in three tiers and assesses
# a voice against them.
#
# Tier is the list an item is declared in rather than a property of the item,
# because the cores are shared objects -- ContourMelody treats as background
# exactly what DiatonicMelody teaches, and one frozen item cannot carry both.
class HeadMusic::Style::Guides::Base
  TIERS = HeadMusic::Style::Guides::Tiers::NAMES

  class << self
    include HeadMusic::Style::Guides::TieredItems

    # Preconditions: is this voice assessable at all?
    def gate_items(*entries, except: nil) = tier_items(:gate, entries, except)

    # What this guide is about.
    def primary_items(*entries, except: nil) = tier_items(:primary, entries, except)

    # Background craft this guide inherits rather than teaches.
    def secondary_items(*entries, except: nil) = tier_items(:secondary, entries, except)

    # A guide whose lists depend on configuration overrides this with a keyword
    # signature. Where a keyword is required, an unconfigured use raises rather
    # than grading a voice against nothing at a plausible 1.0.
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

    # The options are checked by name here, because Ruby's bare "unknown
    # keyword" and "missing keyword" name neither the guide nor what it takes.
    def with(**options)
      reject_unknown_options(options)
      raise ArgumentError, unconfigured_message unless (required_options - options.keys).empty?

      HeadMusic::Style::Guides::Configured.new(self, canonical_options(**options))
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
      HeadMusic::Style::Guides::Tiers.resolve(name, tiers)
    end

    private

    # The class itself, once it is known to have tiers without being configured.
    def configured
      return self if required_options.empty?

      raise ArgumentError, unconfigured_message
    end

    # A guide with a registered configuration overrides this to name it.
    def unconfigured_message
      "#{name} requires configuration. Use #{name}.with(#{required_options.map { |option| "#{option}: ..." }.join(", ")})."
    end

    # A guide overrides this to store its options in one form, so that equal
    # configurations make equal guides.
    def canonical_options(**options) = options

    # Shown as written, so a string key is not mistaken for the option it
    # resembles.
    def reject_unknown_options(options)
      unknown = options.keys - option_names
      return if unknown.empty? || keywords(:keyrest).any?

      if option_names.empty?
        raise ArgumentError, "#{name} takes no configuration, so it cannot be given: #{unknown.join(", ")}"
      end

      raise ArgumentError,
        "#{name} does not take #{unknown.map(&:inspect).join(", ")}. It takes: #{option_names.map(&:inspect).join(", ")}"
    end

    def option_names = keywords(:key, :keyreq)

    def required_options = keywords(:keyreq)

    def keywords(*kinds)
      method(:items_by_tier).parameters.filter_map { |kind, name| name if kinds.include?(kind) }
    end

    def tier_items(tier, entries, except)
      return items_by_tier[tier] if entries.empty? && except.nil?

      declarations[tier] = [*declarations[tier], *HeadMusic::Style::Guides::Tiers.wrap(entries, except)]
      nil
    end

    # Never inherited: a subclass that omits a list gets an empty one.
    def declarations
      @declarations ||= {}
    end
  end
end
