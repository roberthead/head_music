# A module for musical analysis
module HeadMusic::Analysis; end

# Finds the sequences in each voice of a flow: a pattern restated at once at
# a new pitch level. Restatement at the unison or the octave is repetition
# and is refused.
class HeadMusic::Analysis::SequenceFinder
  # Kennan calls a restated two-note figure "not enough to qualify as a
  # sequence" (Counterpoint, 3rd ed., p. 126), and Salzer and Schachter's
  # example of sequences in a cantus firmus brackets groups of three tones
  # (Counterpoint in Composition, Example 1-14). See
  # sequence_finder_corpus_spec.rb.
  MINIMUM_MODEL_NOTES = 3
  SMALLEST_MODEL = 2
  STEPS_PER_OCTAVE = 7

  attr_reader :flow, :minimum_model_notes

  def initialize(flow, minimum_model_notes: MINIMUM_MODEL_NOTES)
    unless minimum_model_notes.is_a?(Integer) && minimum_model_notes >= SMALLEST_MODEL
      raise ArgumentError, "minimum_model_notes: must be an Integer of at least #{SMALLEST_MODEL}"
    end

    @flow = flow
    @minimum_model_notes = minimum_model_notes
    @imitation_finder = HeadMusic::Analysis::ImitationFinder.new(
      flow, minimum_notes: HeadMusic::Analysis::ImitationFinder::SMALLEST_MINIMUM, transformations: [:none], duration_scales: [1]
    )
    @found = {}.compare_by_identity
  end

  def sequences
    @sequences ||= flow.voices.flat_map { |voice| self.in(voice) }.sort_by.with_index { |sequence, order| [sequence.position, order] }.freeze
  end

  def in(voice)
    @found[voice] ||= chosen(candidates(voice)).select { |sequence| model_enough?(sequence) }
      .map { |sequence| sequence.with_companions(companions_of(sequence)) }.sort_by(&:index).freeze
  end

  # Every reading that moves to a new pitch level, before the model is chosen.
  def candidates(voice)
    line = @imitation_finder.line_for(voice)
    imitations = @imitation_finder.between(voice, voice)
    stretches = Stretch.joined(imitations) + Stretch.measured(imitations, line.moves)
    stretches.flat_map { |stretch| Reading.of(line, stretch).sequences }
      .reject { |sequence| (sequence.steps % STEPS_PER_OCTAVE).zero? || scale?(line, sequence) }
  end

  private

  # The matcher refuses a run of one interval in one note value, and a
  # reading cut from a longer stretch can still hold one.
  def scale?(line, sequence)
    line.moves[sequence.index...sequence.end_index].map { |move| [move.steps, move.span] }.uniq.one?
  end

  # First the reading that restates its model the most times before it
  # changes a note, so one that departs at its second statement loses to
  # one that holds. Then the most whole statements, which is the shortest
  # model: the same passage read at double its model has half the
  # statements. Then the most notes, so a figure and its restatement inside
  # a longer model lose to it.
  # Then the whole statements that match the model most, which is the
  # reading that begins where the model does. Between readings still equal,
  # a lead-in and a last statement cut short are the same notes read two
  # ways, and the one whose model begins on a downbeat is kept.
  def chosen(candidates)
    ranked = candidates.sort_by do |sequence|
      whole = sequence.statements.select(&:complete?)
      [
        -sequence.statements.take_while(&:intact?).length, -whole.length, -sequence.model_length, -whole.sum(&:match),
        on_downbeat?(sequence) ? 0 : 1, -sequence.statements.sum(&:match), sequence.index
      ]
    end
    ranked.each_with_object([]) do |sequence, kept|
      kept << sequence if kept.none? { |other| mostly_inside?(sequence, other) || shares_statement?(sequence, other) }
    end
  end

  # A statement belongs to one sequence, the one ranked first. A last
  # statement cut short may still be the model of the next.
  def shares_statement?(sequence, other)
    places = other.statements.map { |statement| [statement.index, statement.length] }
    sequence.statements.select(&:complete?).any? { |statement| places.include?([statement.index, statement.length]) }
  end

  def on_downbeat?(sequence)
    sequence.position.count == 1 && sequence.position.tick.zero?
  end

  def mostly_inside?(sequence, other)
    shared = [sequence.end_index, other.end_index].min - [sequence.index, other.index].max + 1
    shared * 2 > sequence.end_index - sequence.index + 1
  end

  # Tested after the model is chosen, so broken thirds are refused at their
  # two-note model and not read again at four.
  def model_enough?(sequence)
    sequence.model_length >= minimum_model_notes && sequence.model.notes.map { |note| note.pitch.to_i }.uniq.length > 1
  end

  def companions_of(sequence)
    (flow.voices - [sequence.voice]).filter_map { |voice| Accompaniment.new(sequence, @imitation_finder.line_for(voice)).companion }
  end
end
