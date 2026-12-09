module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # Whether a guideline judges one voice, the texture, or the flow. A texture
  # guideline analyses a pair of voices and finds the same faults whichever of
  # the two asks, so a flow is analysed once for each pair. A flow guideline
  # reads every voice and finds the same faults whichever asks, so a flow is
  # analysed once.
  module Scope
    VALUES = %i[voice texture flow].freeze

    DEFAULT = :voice

    def scope(value = nil)
      return declared_scope if value.nil?

      unless VALUES.include?(value)
        raise ArgumentError, "#{name} scope must be one of: #{VALUES.join(", ")} (got #{value.inspect})"
      end

      @declared_scope = value
    end

    def texture?
      scope == :texture
    end

    def flow?
      scope == :flow
    end

    # The companion each per-voice analysis of the voice is given, nil meaning
    # the default.
    def companions_of(voice)
      others = texture? ? voice.flow.voices.reject { |other| other.equal?(voice) } : []
      others.empty? ? [nil] : others
    end

    # The asking voice and its companion for each analysis of a flow: every
    # pair that holds a written voice, asked by the written voice, or by the
    # earlier one when both are written.
    def analysis_pairs(flow, written)
      return [[written.first, nil]] if flow?

      pairs = texture? ? flow.voices.combination(2).select { |pair| pair.intersect?(written) } : []
      return written.map { |voice| [voice, nil] } if pairs.empty?

      pairs.map { |first, second| written.include?(first) ? [first, second] : [second, first] }
    end

    private

    def declared_scope
      return @declared_scope if defined?(@declared_scope)

      superclass.respond_to?(:scope) ? superclass.scope : DEFAULT
    end
  end
end
