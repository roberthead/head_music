# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::SequenceFinder
  # One self-imitation of a line cut into statements one model apart, and the
  # runs of statements that keep one step at one distance.
  class Reading
    Statement = HeadMusic::Analysis::Sequence::Statement
    private_constant :Statement

    def initialize(line, imitation)
      @model_length = imitation.lag
      @slices = line.notes[imitation.leader_index, imitation.lag + imitation.length].each_slice(imitation.lag).to_a
    end

    def sequences
      chains.select { |chain| chain.count(&:complete?) >= 2 }.map { |chain| HeadMusic::Analysis::Sequence.new(chain) }
    end

    private

    def chains
      @slices.drop(1).each_with_object([[Statement.new(@slices.first)]]) do |slice, chains|
        statement = restatement(slice, chains.last)
        if statement
          chains.last << statement
        else
          chains << [Statement.new(slice)]
        end
      end
    end

    # A changed step or distance ends the chain, and so does a slice that
    # keeps none of the model's intervals. Only the last slice can be short,
    # so only a chain's last statement is cut short.
    def restatement(slice, chain)
      return unless long_enough?(slice)

      statement = Statement.new(slice, model: chain.first, previous: chain.last)
      statement if statement.interval_match.positive? && (chain.one? || continues?(chain, statement))
    end

    def long_enough?(slice)
      slice.length == @model_length || (slice.length >= 2 && slice.length * 2 >= @model_length)
    end

    def continues?(chain, statement)
      statement.steps == chain.last.steps && statement.offset == chain.last.offset
    end
  end
end
