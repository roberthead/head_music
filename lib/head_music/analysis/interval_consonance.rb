# Analysis class that combines an interval with a style tradition to determine consonance
class HeadMusic::Analysis::IntervalConsonance
  attr_reader :interval, :style_tradition

  def initialize(interval, style_tradition = HeadMusic::Style::ModernTradition.new)
    @interval = interval
    @style_tradition = style_tradition.is_a?(HeadMusic::Style::Tradition) ?
                       style_tradition :
                       HeadMusic::Style::Tradition.get(style_tradition)
  end

  def classification
    @classification ||= style_tradition.consonance_classification(interval)
  end

  def consonance
    @consonance ||= HeadMusic::Rudiment::Consonance.get(classification)
  end

  delegate(
    :consonant?, :dissonant?, :contextual?, :perfect_consonance?, :imperfect_consonance?,
    :mild_dissonance?, :harsh_dissonance?, :dissonance?,
    to: :consonance
  )
end
