# A module for music rudiments
module HeadMusic::Rudiment; end

# What a rhythmic value and a rhythmic duration share: each is fetched by
# name with an optional tuplet ratio, measures its length from one exact
# fraction of a whole note, and equals what is written the same way.
module HeadMusic::Rudiment::WrittenDuration
  include HeadMusic::Rudiment::DurationComparison

  def self.included(base)
    base.extend(ClassMethods)
  end

  module ClassMethods
    def get(identifier, tuplet: nil)
      written = from_identifier(identifier)
      tuplet ? written&.with_tuplet(tuplet) : written
    end
  end

  # Rational, since a ratio such as 7:4 does not land on whole subticks.
  def exact_subticks
    fraction * HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_WHOLE
  end

  # Rounded half up, once over the whole length.
  def subticks
    exact_subticks.round
  end

  def ticks
    (fraction * HeadMusic::Rudiment::Rhythm::PPQN * 4).to_f
  end

  def total_value
    fraction.to_f
  end

  def ==(other)
    case other
    when self.class, String, Symbol
      to_s == other.to_s
    else
      false
    end
  end

  def eql?(other)
    other.is_a?(self.class) && self == other
  end

  def hash
    to_s.hash
  end
end
