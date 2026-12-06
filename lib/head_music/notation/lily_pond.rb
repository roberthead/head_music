# Parses and renders LilyPond documents as HeadMusic::Content flows
module HeadMusic::Notation::LilyPond
  # The commands that wrap a document rather than appear in its music. The
  # DocumentReader dispatches on them; the MusicReader rejects them.
  ENVELOPE_COMMANDS = Set.new(%w[version header score layout midi]).freeze

  # Interprets a LilyPond document, or a bare music expression, as a
  # flow. Raises before building on anything outside the supported
  # subset, so callers never receive a partial flow.
  def self.parse(lily_pond_string)
    Parser.new(lily_pond_string).flow
  end

  # +transposed:+ says the flow's pitches are already the written ones, so that
  # each part prints its own key and a \transposition naming what it sounds.
  def self.render(flow, **options)
    Writer.new(flow, **options).to_s
  end

  # Raised when a LilyPond string cannot be interpreted
  class ParseError < HeadMusic::Notation::LineParseError
    attr_reader :column

    # Located where the token stands, or nowhere for no token.
    def self.at(token, message, snippet: token&.lexeme)
      new(message, line_number: token&.line, column: token&.column, snippet: snippet)
    end

    def initialize(message, column: nil, **location)
      @column = column
      super(message, **location)
    end
  end

  # Raised for valid LilyPond constructs that this parser does not support
  class UnsupportedFeatureError < ParseError; end

  # Raised when a flow cannot be expressed in the supported LilyPond subset
  class RenderError < HeadMusic::Notation::RenderError; end
end

# Helper classes load in name order; they reference one another only at runtime.
Dir[File.join(__dir__, "lily_pond", "*.rb")].sort.each { |file| require file }
