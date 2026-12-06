# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::SequenceFinder
  # Whether another line moves with a sequence: under each statement it plays
  # what it played under the one before, moved by the sequence's step. It may
  # add notes, and needs no pattern of its own.
  class Accompaniment
    def initialize(sequence, line)
      @sequence = sequence
      @line = line
      @statements = sequence.statements.select(&:complete?)
      @period = @statements[1].onset - @statements[0].onset
    end

    def companion
      run = longest_run
      HeadMusic::Analysis::Sequence::Companion.new(voice: @line.voice, statements: @statements[run.first..(run.last + 1)].freeze) if run
    end

    private

    # Statement indexes, each moving with the statement after it.
    def longest_run
      moving = windows.each_cons(2).map { |window, later| moves_with?(window, later) }
      runs = moving.each_index.select { |index| moving[index] }.slice_when { |index, following| following != index + 1 }
      runs.max_by { |run| [run.length, -run.first] }
    end

    def windows
      @statements.map do |statement|
        span = statement.onset...(statement.onset + @period)
        @line.notes.select { |note| span.cover?(note.onset) }
      end
    end

    def moves_with?(window, later)
      pitches = later.to_h { |note| [note.onset, note.pitch] }
      window.any? && window.all? do |note|
        answer = pitches[note.onset + @period]
        answer && note.pitch.steps_to(answer) == @sequence.steps
      end
    end
  end
end
