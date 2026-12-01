# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::Sequence
  # One statement of a sequence's pattern. A restatement is the model
  # imitated, so it reads an Imitation of the model and one of the statement
  # before it.
  class Statement
    SIGNS = {ascending: 1, none: 0, descending: -1}.freeze

    attr_reader :line_notes

    delegate :notes, :voice, :position, :end_position, :index, :end_index, :onset, to: :@passage
    delegate :transposition, :transposition_direction, to: :@against_previous, allow_nil: true

    def initialize(line_notes, model: nil, previous: nil)
      @line_notes = line_notes.freeze
      @passage = HeadMusic::Analysis::Imitation::Passage.new(line_notes)
      @model_length = model ? model.length : line_notes.length
      @against_model = imitation_of(model)
      @against_previous = imitation_of(previous)
      freeze
    end

    def length = line_notes.length

    def model? = @against_model.nil?

    def complete? = length == @model_length

    def cut_short? = !complete?

    # Whole, with every interval of the model kept.
    def intact? = complete? && interval_match >= 1

    # From the statement before, in whole notes; nil for the model.
    def offset = @against_previous&.delay

    def offset_in_bars = @against_previous&.delay_in_bars

    # Signed diatonic steps from the statement before; nil for the model.
    def steps
      transposition && transposition.steps * SIGNS.fetch(transposition_direction)
    end

    def interval_match = share(:interval_match)

    def duration_match = share(:duration_match)

    def match = (interval_match + duration_match) / 2

    def exact_match = model? ? 1.0 : @against_model.exact_match

    def exact? = model? || @against_model.real?

    private

    def imitation_of(earlier)
      HeadMusic::Analysis::Imitation.new(earlier.line_notes.first(length), line_notes) if earlier
    end

    # The moves a cut-short statement lacks count as not kept.
    def share(aspect)
      return 1.0 if model?

      @against_model.public_send(aspect) * (length - 1) / (@model_length - 1)
    end
  end
end
