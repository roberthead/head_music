# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::SequenceFinder
  # A stretch of a line cut into statements one model apart, and the runs of
  # statements that keep one step at one distance.
  class Reading
    Statement = HeadMusic::Analysis::Sequence::Statement
    private_constant :Statement

    def self.of(line, stretch)
      new(line.notes[stretch.first, stretch.length], stretch.lag)
    end

    def initialize(notes, model_length)
      @model_length = model_length
      @slices = notes.each_slice(model_length).to_a
    end

    def sequences
      chains.select { |chain| sequence?(chain) }.map { |chain| HeadMusic::Analysis::Sequence.new(chain) }
    end

    private

    def sequence?(chain)
      chain.count(&:complete?) >= 2 && (chain.length > 2 || restated?(*chain))
    end

    # A model and one restatement are told from chance only where the
    # restatement keeps every interval, or every one after a pickup that
    # keeps its pitch.
    def restated?(model, restatement)
      restatement.intact? || (pickup_kept?(model, restatement) && body_of(restatement, model).intact?)
    end

    def pickup_kept?(model, restatement)
      model.line_notes.first.pitch == restatement.line_notes.first.pitch
    end

    def body_of(restatement, model)
      Statement.new(restatement.line_notes.drop(1), model: Statement.new(model.line_notes.drop(1)))
    end

    # Each chain begins where the one before it ended. After repetition,
    # which is not a sequence, the last statement is the next model. So may
    # the second of two statements be: Bach states a motive on D and on C
    # and then on E and on G, and C begins the three that rise by thirds.
    # Both readings are kept for the finder to choose between.
    def chains
      chains = []
      first = 0
      while first < @slices.length
        chain = chain_from(first)
        last = first + chain.length - 1
        handed_on = chain.length > 1 && chain_from(last).length > 1
        chains << chain
        first = (handed_on && (chain.length == 2 || repetition?(chain))) ? last : last + 1
      end
      chains
    end

    # Memoized, since a chain handed on is read once to see that it is, and
    # again as the next chain.
    def chain_from(first)
      (@chains_from ||= {})[first] ||= chain_starting(first)
    end

    def chain_starting(first)
      @slices.drop(first + 1).each_with_object([Statement.new(@slices[first])]) do |slice, chain|
        statement = restatement(slice, chain)
        break chain unless statement

        chain << statement
      end
    end

    def repetition?(chain)
      chain.length > 1 && (chain.last.steps % STEPS_PER_OCTAVE).zero?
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
