# A module for style analysis and guidelines.
module HeadMusic::Style; end

# A guide applied to the written voices of a flow together: the texture's
# harmony assessed once, and each written voice's melody assessed on its own.
#
# Answers the protocol GuideAssessment and CompositeAssessment answer. Its
# grade weighs each category alike however many voices were written, so a
# melody and harmony composite is half melody and half harmony.
class HeadMusic::Style::FlowAssessment
  attr_reader :guide, :flow, :voices

  def initialize(guide, flow, voices: nil)
    @guide = guide
    @flow = flow
    @voices = written_voices(voices)
  end

  def voice
    nil
  end

  def assessments
    @assessments ||= members.flat_map { |member| member_assessments(member) }
  end

  def guide_item_assessments
    @guide_item_assessments ||= assessments.flat_map(&:guide_item_assessments)
  end

  def messages
    assessments.flat_map(&:messages)
  end

  def adherent?
    assessments.all?(&:adherent?)
  end

  def assessable?
    assessments.all?(&:assessable?)
  end

  # On the gate factors alone when any member is unassessable, for the reason
  # CompositeAssessment#fitness gives.
  def fitness
    @fitness ||= geometric_mean(fitness_by_category.values)
  end

  def gate_factor
    @gate_factor ||= geometric_mean(category_means(&:gate_factor).values)
  end

  def fitness_by_category
    @fitness_by_category ||= category_means { |assessment| assessable? ? assessment.fitness : assessment.gate_factor }
  end

  private

  def members
    guide.composite? ? guide.guides : [guide]
  end

  def member_assessments(member)
    return [HeadMusic::Style::GuideAssessment.for_flow(member, flow, voices: voices)] if member.category == :harmony

    voices.map { |voice| member.assess(voice) }
  end

  def category_means(&grade)
    assessments.group_by { |assessment| assessment.guide.category }
      .transform_values { |group| geometric_mean(group.map(&grade)) }
  end

  def written_voices(named)
    written = named ? Array(named) : flow.voices.reject(&:cantus_firmus?)
    foreign = written.reject { |voice| flow.voices.include?(voice) }
    raise ArgumentError, "voices: names #{foreign.length} voice(s) not in the flow" if foreign.any?
    raise ArgumentError, "a flow assessment grades at least one written voice" if written.empty?

    flow.voices.select { |voice| written.include?(voice) }.freeze
  end

  def geometric_mean(values)
    values.reduce(:*)**(1.0 / values.length)
  end
end
