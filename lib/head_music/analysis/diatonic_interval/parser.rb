# Reads an interval from its name ("minor third", :perfect_fifth) or its
# shorthand ("m3", "P5"), and refuses anything it cannot read.
class HeadMusic::Analysis::DiatonicInterval::Parser
  NUMBER_NAMES = HeadMusic::Analysis::DiatonicInterval::NUMBER_NAMES
  QUALITY_ABBREVIATIONS = HeadMusic::Analysis::DiatonicInterval::QUALITY_ABBREVIATIONS
  SHORTHAND = /\A([A-Za-z]{1,2})(\d{1,2})\z/
  DOUBLED = /\A([Ad])\1\z/

  def initialize(identifier)
    @identifier = identifier
    @words = expand(identifier.to_s.strip).split(/[_ ]+/)
  end

  # The interval the identifier names, voiced from middle C upward. Every
  # interval of a given name is the same interval, so where it sits is
  # arbitrary; middle C is simply a place to put it.
  def interval
    HeadMusic::Analysis::DiatonicInterval.new(middle_c, higher_pitch)
  end

  private

  def higher_pitch
    HeadMusic::Rudiment::Pitch.from_number_and_letter(middle_c + semitones, middle_c.letter_name.steps_up(steps))
  end

  def semitones
    qualities.fetch(quality) { refuse }
  end

  def qualities
    HeadMusic::Analysis::DiatonicInterval::Semitones.degree_quality_semitones.fetch(degree.to_sym) { refuse }
  end

  # A number named alone is perfect where it can be. A third or a sixth
  # named alone could be either of two, so it is refused.
  def quality
    named = @words[0..-2].join("_")
    named.empty? ? :perfect : named.to_sym
  end

  def degree
    @words.last.to_s
  end

  def steps
    NUMBER_NAMES.index(degree)
  end

  def middle_c
    HeadMusic::Rudiment::Pitch.middle_c
  end

  def expand(text)
    letters, number = SHORTHAND.match(text)&.captures
    return text.downcase unless letters

    "#{quality_for(letters) || refuse} #{NUMBER_NAMES[number.to_i - 1] if number.to_i.positive?}"
  end

  def quality_for(letters)
    return "doubly #{quality_for(letters[0])}" if DOUBLED.match?(letters)

    QUALITY_ABBREVIATIONS[letters.to_sym] ||
      QUALITY_ABBREVIATIONS[letters.upcase.to_sym] ||
      QUALITY_ABBREVIATIONS[letters.downcase.to_sym]
  end

  def refuse
    raise ArgumentError, "#{@identifier.inspect} is not the name of an interval"
  end
end
