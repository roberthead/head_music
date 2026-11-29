# A module for musical analysis
module HeadMusic::Analysis; end

# A pattern one voice states and at once restates at a new pitch level, each
# statement the same step from the one before. Built by SequenceFinder.
#
# A sequence is a voice imitating itself, so it also answers to an
# imitation's names: delay, transposition, unchanged?.
class HeadMusic::Analysis::Sequence
  attr_reader :statements, :companions

  delegate :voice, :position, :index, to: :model
  delegate :length, to: :model, prefix: true
  delegate :end_position, :end_index, :cut_short?, to: :last_statement
  delegate :transposition, :transposition_direction, :steps, :offset, :offset_in_bars, to: :first_restatement

  alias_method :step, :transposition
  alias_method :step_direction, :transposition_direction

  # A sequence's step keeps its direction, which has a setting of its own.
  def transposition_number = transposition.simple_number
  alias_method :delay, :offset
  alias_method :delay_in_bars, :offset_in_bars

  def initialize(statements, companions: [])
    @statements = statements.freeze
    @companions = companions.freeze
    freeze
  end

  def with_companions(companions)
    self.class.new(statements, companions: companions)
  end

  def model = statements.first

  def restatements = statements.drop(1)

  def statement_count = statements.length

  def notes = statements.flat_map(&:notes)

  def interval_match = mean(:interval_match)

  def duration_match = mean(:duration_match)

  def match = mean(:match)

  def exact_match = mean(:exact_match)

  def real? = restatements.all?(&:exact?)

  def kind = real? ? :real : :free

  def unchanged? = true

  # Read against the key signature, so a raised leading tone leaves the key.
  def in_key?
    spellings = voice.flow.key_signature.spellings
    notes.all? { |note| spellings.include?(note.pitch.spelling) }
  end

  def voices = [voice, *companions.map(&:voice)]

  def contrapuntal? = companions.any?

  def melodic? = companions.empty?

  def to_s
    format(
      "%s to %s: %d statements of %d notes, offset %s, %s %s, %s, match %.2f",
      position, end_position, statement_count, model_length, offset, step.name, step_direction, kind, match
    )
  end

  private

  def last_statement = statements.last

  def first_restatement = statements[1]

  def mean(aspect)
    restatements.sum(&aspect) / restatements.length
  end
end
