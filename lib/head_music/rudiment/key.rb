# A module for music rudiments
module HeadMusic::Rudiment; end

# Represents a musical key (major or minor)
class HeadMusic::Rudiment::Key < HeadMusic::Rudiment::QualifiedDiatonicContext
  QUALITIES = %i[major minor].freeze

  # The conventional reading of a signature that carries no interpretation of
  # its own: the major key with that many sharps or flats.
  #
  # A signature underdetermines its key -- two sharps is D major, B minor,
  # E dorian, or A mixolydian -- so this is a fallback for the consumers that
  # cannot proceed without a tonic (LilyPond's \key, and the Diatonic
  # guideline), not a claim about the music.
  #
  # Signatures themselves are unbounded: a theoretical key such as G♯ major
  # counts each double accidental twice and reaches eight. The table stops at
  # seven, because past that there is no conventional major key to name.
  MAJOR_KEY_NAMES_BY_FIFTHS = {
    -7 => "C♭", -6 => "G♭", -5 => "D♭", -4 => "A♭", -3 => "E♭", -2 => "B♭", -1 => "F",
    0 => "C",
    1 => "G", 2 => "D", 3 => "A", 4 => "E", 5 => "B", 6 => "F♯", 7 => "C♯"
  }.freeze

  # @param fifths [Integer] sharps as positive, flats as negative
  # @return [HeadMusic::Rudiment::Key] the major key with that signature
  # @raise [ArgumentError] for a signature outside -7..+7, which names no
  #   conventional major key
  def self.for_fifths(fifths)
    tonic = MAJOR_KEY_NAMES_BY_FIFTHS[fifths]
    raise ArgumentError, "no conventional key for a signature of #{fifths} fifths" if tonic.nil?

    get("#{tonic} major")
  end

  # The major or minor key a signature is written for: the key on its tonic,
  # minor when the signature's scale has a minor third, as a mode's may.
  def self.for_signature(key_signature)
    third = key_signature.scale_type.ascending_intervals.first(2).sum
    get("#{key_signature.tonic_spelling} #{(third == 3) ? :minor : :major}")
  end

  def self.default_qualifier
    :major
  end

  def self.valid_qualifiers
    QUALITIES
  end

  def self.invalid_qualifier_message
    "Quality must be :major or :minor"
  end

  alias_method :quality, :qualifier

  def major?
    quality == :major
  end

  def minor?
    quality == :minor
  end

  def relative
    if major?
      relative_key(-3, tonic_spelling.letter_name.steps_down(2), :minor)
    else
      relative_key(3, tonic_spelling.letter_name.steps_up(2), :major)
    end
  end

  def parallel
    if major?
      self.class.get("#{tonic_spelling} minor")
    else
      self.class.get("#{tonic_spelling} major")
    end
  end

  # The spelling a half step below the tonic: the raised seventh degree in minor.
  def leading_tone_spelling
    spelling_at(-1, tonic_spelling.letter_name.steps_down(1))
  end

  private

  def relative_key(semitones, letter_name, quality)
    self.class.get("#{spelling_at(semitones, letter_name)} #{quality}")
  end

  def spelling_at(semitones, letter_name)
    HeadMusic::Rudiment::Spelling.from_number_and_letter(tonic_spelling.pitch_class.to_i + semitones, letter_name)
  end
end
