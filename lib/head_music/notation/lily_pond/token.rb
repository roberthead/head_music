# A namespace for LilyPond-notation parsing helpers
module HeadMusic::Notation::LilyPond
  # One lexed unit of a LilyPond document.
  #
  # One struct type for all tokens keeps the reader's pattern matching
  # simple; fields that don't apply to a token type are nil. The lexeme is
  # the source text for commands, words, numbers, and unsupported marks,
  # and the unescaped body for strings.
  Token = Data.define(
    :type, :line, :column,
    :lexeme, :letter, :suffix, :octave_marks, :duration, :multiplier, :fraction
  ) do
    def initialize(
      type:, line:, column:,
      lexeme: nil, letter: nil, suffix: nil, octave_marks: nil, duration: nil, multiplier: nil, fraction: nil
    )
      super
    end

    # A lexeme pattern is anything that answers ===, such as a string or a
    # regexp.
    def is?(type, lexeme_pattern)
      self.type == type && lexeme_pattern === lexeme
    end

    # A note that names a pitch alone, as a \transposition or \relative takes.
    def bare_note?
      type == :note && duration.nil? && multiplier.nil?
    end

    # How far the token moves into braces: in for an opener, out for a closer.
    def brace_step
      case type
      when :open_brace then 1
      when :close_brace then -1
      else 0
      end
    end
  end
end
