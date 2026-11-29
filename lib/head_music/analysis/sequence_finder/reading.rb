# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::SequenceFinder
  # One self-imitation of a line cut into statements one model apart, and the
  # runs of statements that keep one step at one distance.
  class Reading
    Statement = HeadMusic::Analysis::Sequence::Statement
    private_constant :Statement

    # A reading from the first note, and from each note of the first model
    # that a changed move leads to. The notes before a sequence can echo the
    # end of its model at another level, and the stretch then begins before
    # the model does.
    def self.all(line, imitation)
      stretch = line.notes[imitation.leader_index, imitation.lag + imitation.length]
      [0, *changed_starts(line.moves, imitation)].map { |start| new(stretch.drop(start), imitation.lag) }
    end

    def self.changed_starts(moves, imitation)
      lag = imitation.lag
      (1..[imitation.length - lag, lag - 1].min).select do |start|
        move, later = moves.values_at(imitation.leader_index + start - 1, imitation.leader_index + start - 1 + lag)
        [move.steps, move.span] != [later.steps, later.span]
      end
    end
    private_class_method :changed_starts

    def initialize(notes, model_length)
      @model_length = model_length
      @slices = notes.each_slice(model_length).to_a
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
          chains << chain_after(chains.last, slice)
        end
      end
    end

    # A statement belongs to one sequence. Repetition is not a sequence, so
    # the last statement of one can be the model of what follows.
    def chain_after(ended, slice)
      model = Statement.new(ended.last.line_notes)
      statement = restatement(slice, [model]) if repetition?(ended)
      statement ? [model, statement] : [Statement.new(slice)]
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
