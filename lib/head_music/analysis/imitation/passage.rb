# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::Imitation
  # The notes one voice plays in an imitation, as its line numbers and
  # times them.
  class Passage
    attr_reader :notes

    def initialize(line_notes)
      @line_notes = line_notes.freeze
      @notes = line_notes.map(&:voice_event).freeze
      freeze
    end

    def voice = notes.first.voice

    def position = notes.first.position

    def end_position = notes.last.next_position

    def index = @line_notes.first.index

    def end_index = @line_notes.last.index

    def onset = @line_notes.first.onset

    def moves
      HeadMusic::Analysis::ImitationFinder::Line.moves(@line_notes)
    end
  end
end
