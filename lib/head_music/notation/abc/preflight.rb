# A namespace for ABC-notation parsing helpers
module HeadMusic::Notation::ABC
  # Boundary checks the Parser runs before it interprets a tune, so a caller
  # never receives a reference to a partially built flow. Each check
  # raises on the first problem it finds and is otherwise a no-op. They run at
  # distinct points of construction — blank input before the header is read,
  # trailing content once the header exists, unsupported tokens after lexing —
  # so each takes exactly the input it inspects rather than sharing state.
  class Preflight
    def self.ensure_input_present(abc_string)
      return unless abc_string.to_s.strip.empty?

      raise ParseError, "ABC input is blank"
    end

    # The lexer treats a blank line as the end of the tune, so anything
    # after it would be silently dropped — most likely another tune.
    def self.reject_content_after_tune(header)
      lines = header.body.lines
      blank_index = lines.find_index { |line| line.strip.empty? }
      extra_index = blank_index && (blank_index + 1...lines.length).find { |index| !lines[index].strip.match?(/\A(%|\z)/) }
      return unless extra_index

      raise ParseError.new(
        "Content after the tune body; parse a book of tunes with ABC.parse_book",
        line_number: header.body_start_line + extra_index,
        snippet: lines[extra_index].strip[0, BodyLexer::SNIPPET_LENGTH]
      )
    end

    def self.reject_unsupported_tokens(tokens)
      reject_token(tokens.find { |token| token.type == :unsupported }, "feature")
    end

    def self.reject_unrecognized_decorations(tokens)
      reject_token(tokens.find { |token| token.type == :decoration && DecorationMapper.classify(token.lexeme).nil? }, "decoration")
    end

    def self.reject_token(token, kind)
      return unless token

      lexeme = token.lexeme
      raise UnsupportedFeatureError.new("Unsupported ABC #{kind} #{lexeme.inspect}", line_number: token.line, snippet: lexeme)
    end
    private_class_method :reject_token
  end
end
