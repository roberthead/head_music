# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::ImitationFinder
  # Finds where one line follows another, under each transformation and
  # duration scale asked for. Given the same line twice it finds where the
  # line restates itself.
  class Matcher
    attr_reader :leader_line, :follower_line, :minimum_notes, :transformations, :duration_scales

    def initialize(leader_line, follower_line, minimum_notes:, transformations:, duration_scales:)
      @leader_line = leader_line
      @follower_line = follower_line
      @minimum_notes = minimum_notes
      @transformations = transformations
      @duration_scales = duration_scales
    end

    def imitations
      transformations.product(duration_scales).flat_map do |transformation, scale|
        Sweep.new(leader_line, follower_line, inverted: transformation == :inversion, scale: scale.to_r, minimum_notes: minimum_notes).imitations
      end
    end

    # A stretch of one alignment, scored +1 for each move that agrees and -1
    # for each that does not. The passage runs to the move of the best score,
    # so it begins and ends on agreeing moves.
    class Run
      # How far the score may fall below its best before the run closes:
      # one changed note is two changed moves, and three in a row end it.
      TOLERANCE = 3

      attr_reader :first_move, :last_move, :agreeing_moves

      def initialize(move)
        @first_move = @last_move = move
        @score = @best = @agreed = @agreeing_moves = 1
      end

      def add(move, agrees)
        @score += agrees ? 1 : -1
        @agreed += 1 if agrees
        return unless @score > @best

        @best = @score
        @last_move = move
        @agreeing_moves = @agreed
      end

      def closed?
        @score <= 0 || @best - @score >= TOLERANCE
      end
    end

    # One transformation at one duration scale, over every alignment of the
    # two lines. Compares Integers: spans are cross-multiplied by the scale.
    class Sweep
      # A tonal answer changes a note at its head, and so its first one or
      # two intervals.
      ENTRY_REACH = 2

      def initialize(leader_line, follower_line, inverted:, scale:, minimum_notes:)
        @leader_notes = leader_line.notes
        @follower_notes = follower_line.notes
        @same_line = leader_line.equal?(follower_line)
        @inverted = inverted
        @scale = scale
        @minimum_moves = minimum_notes - 1
        sign = inverted ? -1 : 1
        @leader_steps = leader_line.moves.map { |move| move.steps * sign }
        @leader_spans = leader_line.moves.map { |move| move.span * scale.numerator }
        @follower_steps = follower_line.moves.map(&:steps)
        @follower_spans = follower_line.moves.map { |move| move.span * scale.denominator }
      end

      def imitations
        offsets.flat_map { |offset| runs_at(offset).filter_map { |run| imitation_for(run, offset) } }
      end

      private

      # An offset pairs leader move i with follower move i - offset. A line
      # can follow itself only from a later note, so the rest is not walked.
      def offsets
        last = @same_line ? -1 : @leader_steps.length - 1
        ((1 - @follower_steps.length)..last)
      end

      def runs_at(offset)
        runs = []
        run = nil
        moves_at(offset).each do |move|
          agrees = agree?(move, move - offset)
          if run
            run.add(move, agrees)
            next unless run.closed?

            runs << run
            run = nil
          elsif agrees
            run = Run.new(move)
          end
        end
        runs << run if run
        runs
      end

      def moves_at(offset)
        ([offset, 0].max...[@leader_steps.length, @follower_steps.length + offset].min)
      end

      def agree?(leader_move, follower_move)
        @leader_steps[leader_move] == @follower_steps[follower_move] && same_rhythm?(leader_move, follower_move)
      end

      def same_rhythm?(leader_move, follower_move)
        @leader_spans[leader_move] == @follower_spans[follower_move]
      end

      def imitation_for(run, offset)
        return unless run.agreeing_moves >= @minimum_moves

        kept = (run.first_move..run.last_move).select { |move| agree?(move, move - offset) }
        return unless varied?(kept) && !own_inversion?(kept)

        from_entry = passage(entry_move(run.first_move, offset), run.last_move, offset)
        return from_entry if @same_line || from_entry&.tonal?

        passage(run.first_move, run.last_move, offset)
      end

      def passage(first_move, last_move, offset)
        leader_notes = @leader_notes[first_move..(last_move + 1)]
        follower_notes = @follower_notes[(first_move - offset)..(last_move + 1 - offset)]
        return unless follower_notes.first.onset > leader_notes.first.onset

        HeadMusic::Analysis::Imitation.new(leader_notes, follower_notes, inverted: @inverted, duration_scale: @scale)
      end

      # One interval in one note value (a scale run, a repeated note) matches
      # every passage like it. Judged on the moves the follower kept, so a
      # bridged change does not lend a scale run its variety.
      def varied?(kept)
        kept.map { |move| [@leader_steps[move], @leader_spans[move]] }.uniq.length > 1
      end

      # Repeated notes are their own inversion, and are reported unchanged.
      def own_inversion?(kept)
        @inverted && kept.all? { |move| @leader_steps[move].zero? }
      end

      # Reaches back from the passage over moves that keep the rhythm, to a
      # note the follower enters on. Between two voices the reach is kept
      # only when it makes a tonal answer; any other changed head is a late
      # start. A line restating itself keeps it, for a pickup.
      def entry_move(first_move, offset)
        (1..ENTRY_REACH).each do |reach|
          leader_move = first_move - reach
          follower_move = leader_move - offset
          break if [leader_move, follower_move].min.negative? || !same_rhythm?(leader_move, follower_move)
          return leader_move if @follower_notes[follower_move].entry
        end
        first_move
      end
    end
  end
end
