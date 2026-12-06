# A module for musical analysis
module HeadMusic::Analysis; end

# A PitchClassSet represents a pitch-class set or pitch collection.
# See also: PitchCollection, PitchClass
class HeadMusic::Analysis::PitchClassSet
  attr_reader :pitch_classes

  delegate :empty?, to: :pitch_classes
  alias_method :empty_set?, :empty?

  def initialize(identifiers)
    @pitch_classes = identifiers.map { |identifier| HeadMusic::Rudiment::PitchClass.get(identifier) }.uniq.sort
  end

  def to_s
    pitch_classes.map(&:to_i).inspect
  end
  alias_method :inspect, :to_s

  def ==(other)
    pitch_classes == other.pitch_classes
  end
  alias_method :equivalent?, :==

  def size
    @size ||= pitch_classes.length
  end

  def monochord?
    size == 1
  end
  alias_method :monad?, :monochord?

  def dichord?
    size == 2
  end
  alias_method :dyad?, :dichord?

  def trichord?
    size == 3
  end

  def tetrachord?
    size == 4
  end

  def pentachord?
    size == 5
  end

  def hexachord?
    size == 6
  end

  def heptachord?
    size == 7
  end

  def octachord?
    size == 8
  end

  def nonachord?
    size == 9
  end

  def decachord?
    size == 10
  end

  def undecachord?
    size == 11
  end

  def dodecachord?
    size == 12
  end

  # Returns the inversion of the pitch class set
  # Inversion maps each pitch class to its inverse around 0
  # For pitch class n, the inversion is (12 - n) mod 12
  def inversion
    @inversion ||=
      self.class.new(
        pitch_classes.map { |pc| (12 - pc.to_i) % 12 }
      )
  end

  # The most compact rotation, transposed to begin at 0.
  def normal_form
    return self if size <= 1

    @normal_form ||= self.class.new(most_compact_rotation)
  end

  # The normal form or its inversion's, whichever is packed further left.
  def prime_form
    return self if empty?

    @prime_form ||= self.class.new([most_compact_rotation, inversion.most_compact_rotation].min)
  end

  protected

  # The smallest span first, then the smallest intervals from the left.
  def most_compact_rotation
    @most_compact_rotation ||= begin
      numbers = pitch_classes.map(&:to_i)
      rotations = numbers.each_index.map { |index| numbers.rotate(index).map { |number| (number - numbers[index]) % 12 } }
      rotations.min_by { |rotation| [rotation.last, *rotation] }
    end
  end
end
