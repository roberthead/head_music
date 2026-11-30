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

    # The matcher compares a statement with the one before it, so one
    # changed statement breaks its stretch twice. These are read instead
    # from each note within a model's length of where the voice restates
    # itself, and measured against their own first model.
    def self.measured(imitations, moves)
      starts = imitations.flat_map do |imitation|
        earliest = [imitation.leader_index - imitation.lag + 1, 0].max
        (earliest..imitation.leader_index + imitation.lag - 1).map { |first| [first, imitation.lag] }
      end
      starts.uniq
        .map { |first, lag| new(first: first, length: lag, lag: lag).measured_on(moves) }.select { |stretch| stretch.sequential?(moves) }
    end

    # Changed statements count beside one that restates the model whole,
    # or where each of two or more changes the model at the same notes.
    def sequential?(moves)
      kept = (1...length / lag).map do |statement|
        start = first + statement * lag
        (start...start + lag - 1).map { |index| kept?(moves, index) }
      end
      kept.any?(&:all?) || (kept.length > 1 && kept.uniq.one?)
    end

    def restated? = length >= 2 * lag

    # Runs on while the line keeps the first model's moves, through changed
    # moves as the imitation matcher bridges them, and ends at the last
    # move kept. A move that keeps its interval in another rhythm neither
    # adds nor costs.
    def measured_on(moves)
      score = best = 0
      stop = first + lag
      (first + lag...moves.length).each do |index|
        break if score <= best - HeadMusic::Analysis::ImitationFinder::Matcher::Run::TOLERANCE

        kept = kept?(moves, index)
        score += if kept
          1
        else
          (steps_kept?(moves, index) ? 0 : -1)
        end
        best, stop = score, index + 2 if kept && score >= best
      end
      with(length: stop - first)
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
      steps_kept?(moves, index) && moves[index].span == model_move(moves, index).span
    end

    def steps_kept?(moves, index)
      moves[index].steps == model_move(moves, index).steps
    end

    def model_move(moves, index)
      moves[first + (index - first) % lag]
    end
  end
end
