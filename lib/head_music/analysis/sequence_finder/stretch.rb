# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::SequenceFinder
  # The notes of a line that restate what lies one model before them, with
  # the first model: where the line's notes begin, how many there are, and
  # the model's length in notes.
  Stretch = Data.define(:first, :length, :lag) do
    # The stretches that hold a model and a whole restatement. The matcher
    # ends a stretch where a statement stops agreeing with the one before
    # it, so a pattern that changes the same note in every statement comes
    # back as one stretch for each pair of statements. Those that share
    # notes and are cut alike are one stretch.
    def self.joined(imitations)
      stretches = imitations.map { |imitation| new(first: imitation.leader_index, length: imitation.lag + imitation.length, lag: imitation.lag) }
      stretches.select(&:restated?).sort_by { |stretch| [stretch.lag, stretch.first] }.each_with_object([]) do |stretch, joined|
        joined << if joined.last&.continued_by?(stretch)
          joined.pop.through(stretch)
        else
          stretch
        end
      end
    end

    def restated? = length >= 2 * lag

    # The matcher compares a statement with the one before it, so a whole
    # statement after a changed one is cut where the change was. The stretch
    # runs on for as long as the line keeps the moves of the first model.
    def run_on(moves)
      stop = first + length
      stop += 1 while stop <= moves.length && kept?(moves, stop - 1)
      with(length: stop - first)
    end

    # The notes of the first model that a changed move leads to, counted
    # from the first, as far as two whole statements still follow.
    def changed_starts(moves)
      (1..[length - 2 * lag, lag - 1].min).reject { |start| kept?(moves, first + start - 1 + lag) }
    end

    def continued_by?(other)
      other.lag == lag && other.first < first + length && ((other.first - first) % lag).zero?
    end

    def through(other)
      with(length: other.first + other.length - first)
    end

    private

    # Whether a move is the move at its place in the first model.
    def kept?(moves, index)
      move = moves[index]
      model_move = moves[first + (index - first) % lag]
      move.steps == model_move.steps && move.span == model_move.span
    end
  end
end
