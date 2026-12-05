# A module for musical analysis
module HeadMusic::Analysis; end

# A chord named by the degree of its root in a key: V7 in G major. An applied
# chord counts its degree in the key of the degree it is applied to, so V7/V
# in C major is the dominant seventh of G, on D.
#
# In minor the degree is the letter of the root, so VII is the triad on the
# subtonic and vii° the triad on the leading tone, told apart by quality.
class HeadMusic::Analysis::RomanNumeral < Data.define(:degree, :quality, :inversion, :applied_to, :key)
  NUMERALS = %w[I II III IV V VI VII].freeze
  UPPER_CASE = %i[major_triad major_minor_seventh_chord].freeze
  SYMBOLS = {diminished_triad: "°", diminished_seventh_chord: "°", half_diminished_seventh_chord: "ø"}.freeze
  TRIAD_FIGURES = ["", "6", "64"].freeze
  SEVENTH_FIGURES = %w[7 65 43 42].freeze
  SEVENTH_CHORDS = HeadMusic::Analysis::ChordVocabulary::QUALITIES.select { |quality| quality.end_with?("seventh_chord") }.freeze
  ON_LEADING_TONE = SYMBOLS.keys.freeze

  def initialize(degree:, quality:, key:, inversion: 0, applied_to: nil)
    quality = quality.to_sym if quality.respond_to?(:to_sym)
    key = HeadMusic::Rudiment::Key.get(key) unless key.nil?
    super
    validate
  end

  def numeral
    base = NUMERALS[degree - 1]
    base = base.downcase unless UPPER_CASE.include?(quality)
    "#{base}#{SYMBOLS[quality]}#{figure}#{"/#{applied_to}" if applied?}"
  end

  def to_s = "#{numeral} in #{key.name}"

  def figure = figures[inversion]

  def applied? = !applied_to.nil?

  def seventh? = SEVENTH_CHORDS.include?(quality)

  # The key the degree is counted in: the tonicized key of an applied chord.
  def local_key
    return key unless applied?

    minor = applied_to == applied_to.downcase
    tonicized = with(degree: NUMERALS.index(applied_to.upcase) + 1, quality: minor ? :minor_triad : :major_triad, inversion: 0, applied_to: nil)
    HeadMusic::Rudiment::Key.get("#{tonicized.root_spelling} #{minor ? :minor : :major}")
  end

  def root_spelling
    context = local_key
    return leading_tone_of(context) if degree == 7 && context.minor? && ON_LEADING_TONE.include?(quality)

    context.spellings[degree - 1]
  end

  # Root, third, fifth, and seventh, whatever the inversion.
  def spellings = self.class.spellings_of(self)

  def pitch_classes = spellings.map(&:pitch_class)

  def pitch_class_numbers = pitch_classes.map(&:to_i)

  def inspect = "#<#{self.class.name} #{self}>"

  # A value is frozen and so cannot remember its own spellings, which are
  # asked for with every note a beat is tested against.
  def self.spellings_of(numeral)
    @spellings ||= {}
    @spellings[numeral] ||= HeadMusic::Analysis::Sonority.get(numeral.quality, root: "#{numeral.root_spelling}4")
      .pitch_collection.pitches.map(&:spelling).freeze
  end

  private

  def figures = seventh? ? SEVENTH_FIGURES : TRIAD_FIGURES

  def leading_tone_of(context)
    tonic = context.tonic_spelling
    HeadMusic::Rudiment::Spelling.from_number_and_letter(tonic.pitch_class.to_i - 1, tonic.letter_name.steps_down(1))
  end

  def validate
    raise ArgumentError, "degree: must be 1 to 7, not #{degree.inspect}" unless degree.is_a?(Integer) && (1..7).cover?(degree)
    unless HeadMusic::Analysis::ChordVocabulary::QUALITIES.include?(quality)
      raise ArgumentError, "quality: #{quality.inspect} is not in the chord vocabulary"
    end
    unless inversion.is_a?(Integer) && (0...figures.length).cover?(inversion)
      raise ArgumentError, "inversion: #{inversion.inspect} is not an inversion of a #{quality.to_s.tr("_", " ")}"
    end
    raise ArgumentError, "key: must be a major or minor Key" unless key&.tonic_spelling

    validate_applied_to
  end

  def validate_applied_to
    return if applied_to.nil?
    return if applied_to.is_a?(String) && (NUMERALS.include?(applied_to) || NUMERALS.include?(applied_to.swapcase))

    raise ArgumentError, "applied_to: must be a bare numeral such as \"V\" or \"ii\", not #{applied_to.inspect}"
  end
end
