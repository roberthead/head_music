# A Guideline is one rule of craft: subclasses find faults in a voice and
# report them as marks. The class is the rule; instances are the analysis
# context, private to .assess, which returns a frozen GuideItemAssessment.
#
# The rule's own work -- marks and the fitness they add up to -- is here. What
# a subclass reads to do that work comes from the context mixins, what the
# rule says about a fault comes from Wording, and how much it weighs against
# its siblings comes from Strength.
class HeadMusic::Style::Guideline
  extend HeadMusic::Style::Guideline::Wording
  extend HeadMusic::Style::Guideline::Strength
  extend HeadMusic::Style::Guideline::Scope

  include HeadMusic::Style::Guideline::VoiceContext
  include HeadMusic::Style::Guideline::HarmonicContext
  include HeadMusic::Style::Guideline::MelodicContext

  attr_reader :voice

  delegate(
    :flow,
    :highest_pitch,
    :lowest_pitch,
    :highest_notes,
    :lowest_notes,
    :melodic_note_pairs,
    :melodic_intervals,
    :notes,
    :notes_not_in_key,
    :voice_events,
    :range,
    :rest_events,
    to: :voice
  )

  delegate :key_signature, to: :flow
  delegate :tonic_spelling, to: :key_signature

  def initialize(voice, companion: nil, viewer: nil, **options)
    @voice = voice
    @companion = companion
    @viewer = viewer
    @options = options
  end

  # Strength rides beside the configuration rather than inside it: config is
  # splatted into the analyzer, returned as an I18n interpolation value, and --
  # worst -- decides item equality, so an overridden ApproachPerfectionContrarily
  # inside config would fall out of the core-membership partition and be graded
  # as a taught rule at full primary weight.
  def self.with(strength: nil, **options)
    HeadMusic::Style::GuideItem.new(self, options, strength: strength)
  end

  # Asked by every item built on the guideline, so a setting is refused
  # however the item was made.
  def self.check_config(config)
  end

  # For a guideline configured with a count. Zero and a fraction would grade,
  # and a string would fail only once a voice was measured against it.
  def self.positive_integer(value)
    return value if value.is_a?(Integer) && value.positive?

    raise ArgumentError, "#{name} takes a positive whole number, not #{value.inspect}"
  end
  private_class_method :positive_integer

  def self.assess(voice, guide_item, tier)
    analyses = companions_of(voice).map do |companion|
      new(voice, companion: companion, viewer: (voice if flow?), **guide_item.config)
    end
    combined(analyses, guide_item, tier, voice: voice, voices: [voice])
  end

  def self.assess_flow(flow, guide_item, tier, voices:)
    raise ArgumentError, "a flow assessment grades at least one written voice" if voices.empty?

    analyses = analysis_pairs(flow, voices).map { |asker, companion| new(asker, companion: companion, **guide_item.config) }
    combined(analyses, guide_item, tier, voice: nil, voices: voices)
  end

  def self.combined(analyses, guide_item, tier, voice:, voices:)
    marks = analyses.map(&:reported_marks)
    fitness = analyses.map(&:fitness).reduce(:*)
    reporter = analyses[marks.index(&:any?) || 0]
    HeadMusic::Style::GuideItemAssessment.new(
      voice: voice,
      voices: voices,
      guide_item: guide_item,
      tier: tier,
      marks: marks,
      fitness: fitness,
      violation_key: reporter.violation_key,
      violation_values: reporter.violation_values
    )
  end
  private_class_method :combined

  # Marks may be one, many, or nil depending on the guideline.
  def reported_marks
    [marks].flatten.compact
  end

  def fitness
    mark_fitnesses = reported_marks.map(&:fitness)
    return 1.0 if mark_fitnesses.empty?

    mark_fitnesses.reduce(1, :*)**(1.0 / [fitness_denominator, 1].max)
  end

  def adherent?
    fitness == 1
  end

  def has_notes?
    !!first_note
  end

  def start_position
    reported_marks.map(&:start_position).min
  end

  def end_position
    reported_marks.map(&:end_position).max
  end

  # Decided during analysis, so a guideline with more than one way to fail
  # names the one it found -- see ConsonantClimax.
  def violation_key
    self.class.violation_key(options)
  end

  # Only what this violation adds. The item's own interpolations are rebuilt at
  # render time, so an assessment made under one locale reads right in another.
  def violation_values
    {}
  end

  # Signpost rather than enforcement: send still reaches it, and specs do. The
  # guarantee that matters is that .assess is the only caller in lib.
  private_class_method :new

  protected

  attr_reader :options, :viewer

  def phrases_of(line)
    (@phrases_by_voice ||= HeadMusic::Style::Guideline::Phrases.by_voice)[line]
  end

  # A mark on each three consecutive notes, no rest between them, that the
  # block finds at fault.
  def mark_unbroken_triples(&faulty)
    phrases_of(voice).flat_map { |phrase| phrase.each_cons(3).select(&faulty) }
      .map { |triple| HeadMusic::Style::Mark.for_all(triple) }
  end

  # An empty voice has nowhere to put a mark, and no marks means a fitness of
  # 1.0 -- which is how an empty voice used to grade perfectly.
  def no_voice_events_mark
    HeadMusic::Style::Mark.new(
      HeadMusic::Content::Position.new(flow, "1:1"),
      HeadMusic::Content::Position.new(flow, "2:1"),
      fitness: 0
    )
  end

  # Subclasses override with an opportunity count to score by violation rate
  # rather than raw count.
  def fitness_denominator
    1
  end
end
