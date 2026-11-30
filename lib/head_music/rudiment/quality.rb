# A module for music rudiments
module HeadMusic::Rudiment; end

# A quality is a categorization of an interval.
class HeadMusic::Rudiment::Quality < HeadMusic::Rudiment::Base
  SHORTHAND = {
    perfect: "P",
    major: "M",
    minor: "m",
    diminished: "d",
    augmented: "A",
    doubly_diminished: "dd",
    doubly_augmented: "AA"
  }.freeze
  NAMES = SHORTHAND.keys
  UNALTERED = %i[perfect major minor].freeze
  # Two double accidentals pulling against each other reach no further.
  MULTIPLES = %w[doubly triply quadruply quintuply].freeze
  MULTIPLE = /\A(#{MULTIPLES.join("|")})_(diminished|augmented)\z/

  PERFECT_INTERVAL_MODIFICATION = {
    -2 => :doubly_diminished,
    -1 => :diminished,
    0 => :perfect,
    1 => :augmented,
    2 => :doubly_augmented
  }.freeze

  MAJOR_INTERVAL_MODIFICATION = {
    -2 => :diminished,
    -1 => :minor,
    0 => :major,
    1 => :augmented,
    2 => :doubly_augmented
  }.freeze

  def self.get(identifier)
    identifier = key(identifier)
    fetch_or_register(identifier) if NAMES.include?(identifier) || MULTIPLE.match?(identifier)
  end

  def self.key(identifier)
    identifier.to_s.tr(" ", "_").to_sym
  end
  private_class_method :key

  def self.from(starting_quality, delta)
    return unless %i[perfect major].include?(starting_quality)
    return starting_quality.to_s if delta.zero?
    return "minor" if starting_quality == :major && delta == -1

    size = (starting_quality == :major && delta.negative?) ? -delta - 1 : delta.abs
    [(MULTIPLES.fetch(size - 2) if size > 1), delta.negative? ? "diminished" : "augmented"].compact.join(" ")
  end

  attr_reader :name

  def initialize(name)
    @name = name
  end

  def to_s
    name.to_s.tr("_", " ")
  end

  def ==(other)
    to_s == other.to_s.tr("_", " ")
  end

  def shorthand
    SHORTHAND.fetch(name) do
      multiple, alteration = name.to_s.split("_")
      SHORTHAND.fetch(alteration.to_sym) * (MULTIPLES.index(multiple) + 2)
    end
  end

  def altered?
    !UNALTERED.include?(name)
  end

  def article
    %w[a e i o u h].include?(name.to_s.first) ? "an" : "a"
  end

  NAMES.each do |method_name|
    define_method(:"#{method_name}?") { name == method_name }
  end

  private_class_method :new
end
