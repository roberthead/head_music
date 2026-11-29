# A module for musical analysis
module HeadMusic::Analysis; end

# One voice following another: a passage of the leader and the passage of the
# follower that restates it later, note for note. The follower may transpose
# the passage, turn it upside down, or play it in longer or shorter values,
# and may change some of its intervals or durations; the shares say how much
# of the passage it kept.
#
# Built by ImitationFinder. When leader and follower are the same voice, the
# voice restates itself, as in a sequence.
class HeadMusic::Analysis::Imitation
  DIRECTIONS = {1 => :ascending, 0 => :none, -1 => :descending}.freeze
  INVERTIBLE = (2..7)
  INVERSION_SUM = 9

  Agreement = Data.define(:steps, :span, :exact)

  attr_reader :duration_scale, :transposition

  delegate :voice, :notes, :position, :end_position, :index, :end_index, to: :leader_passage, prefix: :leader
  delegate :voice, :notes, :position, :end_position, :index, :end_index, to: :follower_passage, prefix: :follower

  alias_method :leader, :leader_voice
  alias_method :follower, :follower_voice

  def initialize(leader_line_notes, follower_line_notes, inverted: false, duration_scale: 1)
    @leader_passage = Passage.new(leader_line_notes)
    @follower_passage = Passage.new(follower_line_notes)
    @inverted = inverted
    @duration_scale = duration_scale.to_r
    @agreements = leader_passage.moves.zip(follower_passage.moves).map { |pair| agreement(*pair) }.freeze
    @transposition = HeadMusic::Analysis::DiatonicInterval.new(*level_pair.map(&:pitch))
    @tonal = tonal_answer?
    freeze
  end

  def length = leader_notes.length

  # For one voice against itself, the length of the model in notes.
  def lag = follower_index - leader_index

  # In whole notes, so it compares with RhythmicDuration#fraction.
  def delay
    Rational(follower_passage.onset - leader_passage.onset, HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_WHOLE)
  end

  def delay_in_bars
    meter = leader_position.meter
    delay / (meter.counts_per_bar * meter.count_unit.fraction)
  end

  def transposition_direction
    leader_note, follower_note = level_pair
    DIRECTIONS.fetch(follower_note.pitch <=> leader_note.pitch)
  end

  # The simple number of the level the follower answers at, counted upward:
  # a fourth below and a fifth above both answer at the fifth.
  def transposition_number
    number = transposition.simple_number
    (transposition_direction == :descending && INVERTIBLE.cover?(number)) ? INVERSION_SUM - number : number
  end

  def inverted? = @inverted

  def augmented? = duration_scale > 1

  def diminished? = duration_scale < 1

  def changes
    [(:inversion if inverted?), (:augmentation if augmented?), (:diminution if diminished?)].compact.freeze
  end

  def unchanged? = changes.empty?

  def interval_match = share(:steps)

  def duration_match = share(:span)

  def exact_match = share(:exact)

  def match = (interval_match + duration_match) / 2

  def real? = unchanged? && @agreements.all?(&:exact)

  # The proper answer at the fifth: the subject's dominant answered by the
  # tonic at the head, and nothing else changed.
  def tonal? = @tonal

  def kind
    return :real if real?

    tonal? ? :tonal : :free
  end

  def self_imitation? = leader.equal?(follower)

  def to_s
    format(
      "%s to %s followed at %s to %s: %d notes, delay %s, %s %s, %s, intervals %.2f, durations %.2f",
      leader_position, leader_end_position, follower_position, follower_end_position, length, delay,
      transposition.name, transposition_direction, changes.empty? ? "unchanged" : changes.join(" and "),
      interval_match, duration_match
    )
  end

  private

  attr_reader :leader_passage, :follower_passage

  def agreement(leader_move, follower_move)
    sign = inverted? ? -1 : 1
    steps = follower_move.steps == sign * leader_move.steps
    span = follower_move.span == leader_move.span * duration_scale
    Agreement.new(steps: steps, span: span, exact: steps && span && follower_move.semitones == sign * leader_move.semitones)
  end

  def share(aspect)
    @agreements.count(&aspect).fdiv(@agreements.length)
  end

  def tonal_answer?
    return false unless unchanged? && duration_match == 1 && !real?

    level = level_pair.map(&:pitch).then { |leader_pitch, follower_pitch| leader_pitch.steps_to(follower_pitch) }
    TonalAnswer.new(leader_notes, follower_notes, level: level).tonal?
  end

  # The notes at the first move the follower keeps whole, so a tonal answer
  # reports the level of its body and not of its changed head.
  def level_pair
    index = @agreements.index { |agreement| agreement.steps && agreement.span } || 0
    [leader_notes[index], follower_notes[index]]
  end
end
