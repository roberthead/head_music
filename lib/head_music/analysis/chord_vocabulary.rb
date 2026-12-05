# A module for musical analysis
module HeadMusic::Analysis; end

# The chords of the eighteenth-century vocabulary: three triads and four
# seventh chords on each of the twelve roots.
module HeadMusic::Analysis::ChordVocabulary
  QUALITIES = %i[
    major_triad
    minor_triad
    diminished_triad
    major_minor_seventh_chord
    minor_minor_seventh_chord
    half_diminished_seventh_chord
    diminished_seventh_chord
  ].freeze

  # Pitch classes by number, the root first, then the third, fifth, and seventh.
  Chord = Data.define(:root_number, :quality, :pitch_class_numbers) do
    def seventh? = pitch_class_numbers.length == 4

    def triad? = !seventh?

    def include?(pitch_class_number) = pitch_class_numbers.include?(pitch_class_number)
  end

  # All 84, by root and then in the order of QUALITIES, so the chord on a root
  # number and a quality is at root_number * 7 + QUALITIES.index(quality).
  def self.chords
    @chords ||= (0..11).flat_map do |root_number|
      shapes.map do |quality, shape|
        Chord.new(root_number, quality, shape.map { |number| (number + root_number) % 12 }.freeze)
      end
    end.freeze
  end

  def self.seventh_chords
    @seventh_chords ||= chords.select(&:seventh?).freeze
  end

  def self.chord(root_number, quality)
    index = QUALITIES.index(quality.to_sym)
    raise ArgumentError, "unknown quality #{quality.inspect}; expected one of #{QUALITIES.inspect}" unless index

    chords[(root_number % 12) * QUALITIES.length + index]
  end

  # Whether a handful of pitches belongs to one chord, complete or not: C, E,
  # and B flat are a dominant seventh chord without its fifth. Each triad lies
  # inside a seventh chord, so the seventh chords are enough to test.
  def self.include?(pitches)
    numbers = pitches.map { |pitch| pitch.pitch_class.to_i }.uniq
    seventh_chords.any? { |chord| (numbers - chord.pitch_class_numbers).empty? }
  end

  def self.shapes
    @shapes ||= QUALITIES.to_h do |quality|
      [quality, HeadMusic::Analysis::Sonority.get(quality).pitch_collection.pitch_classes.map(&:to_i)]
    end
  end
  private_class_method :shapes
end
