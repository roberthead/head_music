# A namespace for LilyPond-notation parsing helpers
module HeadMusic::Notation::LilyPond
  # Converts the argument of a \time command into a meter.
  #
  # The signature is validated textually before Meter.get sees it: the
  # rudiment memoizes whatever it is handed, and a zero numerator makes
  # position arithmetic loop forever.
  class MeterReader
    SIGNATURE_PATTERN = %r{\A(\d+)/(\d+)\z}
    MAX_DENOMINATOR = 256

    def self.meter(token)
      top, bottom = token&.is?(:number, SIGNATURE_PATTERN) ? token.lexeme.split("/").map(&:to_i) : [0, 0]
      raise ParseError.at(token, %(Invalid \\time signature "#{token&.lexeme}")) unless top.positive? && valid_denominator?(bottom)

      HeadMusic::Rudiment::Meter.get("#{top}/#{bottom}")
    end

    def self.valid_denominator?(bottom)
      bottom.positive? && bottom <= MAX_DENOMINATOR && (bottom & (bottom - 1)).zero?
    end
    private_class_method :valid_denominator?
  end
end
