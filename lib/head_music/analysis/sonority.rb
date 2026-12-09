# A module for musical analysis
module HeadMusic::Analysis; end

# A Sonority describes a set of pitch class intervalic relationships.
# For example, a minor triad, or a major-minor seventh chord.
# The Sonority class is a factory for returning one of its subclasses.
class HeadMusic::Analysis::Sonority
  SONORITIES = {
    major_triad: %w[M3 P5],
    minor_triad: %w[m3 P5],
    diminished_triad: %w[m3 d5],
    augmented_triad: %w[M3 A5],
    major_minor_seventh_chord: %w[M3 P5 m7],
    major_major_seventh_chord: %w[M3 P5 M7],
    minor_minor_seventh_chord: %w[m3 P5 m7],
    minor_major_seventh_chord: %w[m3 P5 M7],
    half_diminished_seventh_chord: %w[m3 d5 m7],
    diminished_seventh_chord: %w[m3 d5 d7],
    dominant_ninth_chord: %w[M2 M3 P5 m7],
    dominant_minor_ninth_chord: %w[m2 M3 P5 m7],
    minor_ninth_chord: %w[M2 m3 P5 m7],
    major_ninth_chord: %w[M2 M3 P5 M7],
    six_nine_chord: %w[M2 M3 P5 M6],
    minor_six_nine_chord: %w[M2 m3 P5 M6],
    suspended_four_chord: %w[P4 P5],
    suspended_two_chord: %w[M2 P5],
    quartal_chord: %w[P4 m7]
  }.freeze

  DEFAULT_ROOT = "C4"

  # Factory method to get a sonority by identifier
  # Returns a Sonority with pitches starting at the default root (C4)
  #
  # @param identifier [Symbol, String] the sonority identifier (e.g., :major_triad)
  # @param root [String] the root pitch (default: "C4")
  # @param inversion [Integer] the inversion number (default: 0 for root position)
  # @return [Sonority, nil] the sonority object, or nil if identifier not found
  def self.get(identifier, root: DEFAULT_ROOT, inversion: 0)
    interval_shorthands = SONORITIES[identifier.to_sym]
    return nil unless interval_shorthands

    root_pitch = HeadMusic::Rudiment::Pitch.get(root)
    pitches = [root_pitch] + interval_shorthands.map do |shorthand|
      HeadMusic::Analysis::DiatonicInterval.get(shorthand).above(root_pitch)
    end
    pitch_collection = HeadMusic::Analysis::PitchCollection.new(pitches)
    inversion.times { pitch_collection = pitch_collection.invert }
    new(pitch_collection)
  end

  # Returns all available sonority identifiers
  # @return [Array<Symbol>] array of sonority identifiers
  def self.identifiers
    SONORITIES.keys
  end

  attr_reader :pitch_collection

  delegate :reduction, :inversions, to: :pitch_collection
  delegate :empty?, :empty_set?, to: :pitch_collection
  delegate :monochord?, :monad, :dichord?, :dyad?, :trichord?, :tetrachord?, :pentachord?, :hexachord?, to: :pitch_collection
  delegate :heptachord?, :octachord?, :nonachord?, :decachord?, :undecachord?, :dodecachord?, to: :pitch_collection
  delegate :pitch_class_set, :pitch_class_set_size, to: :pitch_collection
  delegate :scale_degrees_above_bass_pitch, to: :pitch_collection
  delegate :triad?, :seventh_chord?, :tertian?, to: :pitch_collection

  def initialize(pitch_collection)
    @pitch_collection = pitch_collection
    identifier
  end

  def identifier
    return @identifier if defined?(@identifier)

    @identifier = SONORITIES.keys.detect { |key| inversion_shorthands.include?(SONORITIES[key]) }
  end

  def inversion
    @inversion ||= inversion_shorthands.index(SONORITIES[identifier])
  end

  def inversion_shorthands
    @inversion_shorthands ||= inversions.map do |inversion|
      inversion.diatonic_intervals_above_bass_pitch.map(&:shorthand)
    end
  end

  def root_position
    @root_position ||= inversions[inversion]
  end

  # Judged from the bass, as counterpoint judges a chord: every interval above
  # the bass is consonant, and so is every interval between the pitches above
  # it, where a perfect fourth counts because the bass supports it. A 6/3 is
  # consonant and a 6/4 is not, and an incomplete chord has an answer. The
  # diminished 6/3 is dissonant, though strict counterpoint admits it "as if
  # it were a consonance" (Salzer and Schachter, p. 27).
  def consonant?
    return @consonant if defined?(@consonant)

    @consonant = !empty? &&
      pitch_collection.diatonic_intervals_above_bass_pitch.all?(&:consonant?) &&
      intervals_between_upper_pitches.all? { |interval| interval.consonant? || supported_fourth?(interval) }
  end

  def secundal?
    @secundal ||= inversions.detect { |inversion| interval_ratio(inversion, &:second?) > 0.5 }
  end

  def quartal?
    @quartal ||= inversions.detect do |inversion|
      interval_ratio(inversion) { |interval| interval.fourth? || interval.fifth? } > 0.5
    end
  end
  alias_method :quintal?, :quartal?

  def diatonic_intervals_above_bass_pitch
    return [] unless identifier

    @diatonic_intervals_above_bass_pitch ||=
      SONORITIES[identifier].map { |shorthand| HeadMusic::Analysis::DiatonicInterval.get(shorthand) }
  end

  def ==(other)
    other = HeadMusic::Analysis::PitchCollection.new(other) if other.is_a?(Array)
    other = self.class.new(other) if other.is_a?(HeadMusic::Analysis::PitchCollection)
    identifier == other.identifier
  end

  private

  def intervals_between_upper_pitches
    pitch_collection.pitches_above_bass_pitch.combination(2).map do |lower, higher|
      HeadMusic::Analysis::DiatonicInterval.new(lower, higher)
    end
  end

  def supported_fourth?(interval)
    interval.perfect? && interval.simple_number == 4
  end

  # Fraction of an inversion's diatonic intervals that satisfy the given predicate.
  def interval_ratio(inversion, &predicate)
    intervals = inversion.diatonic_intervals
    intervals.count(&predicate).to_f / intervals.length
  end
end
