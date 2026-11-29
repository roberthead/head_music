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

  attr_reader :leader_notes, :follower_notes, :duration_scale, :transposition

  def initialize(leader_line_notes, follower_line_notes, inverted: false, duration_scale: 1)
    @leader_line_notes = leader_line_notes.freeze
    @follower_line_notes = follower_line_notes.freeze
    @leader_notes = leader_line_notes.map(&:voice_event).freeze
    @follower_notes = follower_line_notes.map(&:voice_event).freeze
    @inverted = inverted
    @duration_scale = duration_scale.to_r
    @agreements = move_pairs.map { |pair| agreement(*pair) }.freeze
    @transposition = HeadMusic::Analysis::DiatonicInterval.new(*level_pair.map(&:pitch))
    freeze
  end

  def leader = leader_notes.first.voice

  def follower = follower_notes.first.voice

  def length = leader_notes.length

  def leader_position = leader_notes.first.position

  def follower_position = follower_notes.first.position

  def leader_end_position = leader_notes.last.next_position

  def follower_end_position = follower_notes.last.next_position

  def leader_index = @leader_line_notes.first.index

  def follower_index = @follower_line_notes.first.index

  def follower_end_index = @follower_line_notes.last.index

  # For one voice against itself, the length of the model in notes.
  def lag = follower_index - leader_index

  # In whole notes, so it compares with RhythmicDuration#fraction.
  def delay
    Rational(@follower_line_notes.first.onset - @leader_line_notes.first.onset, HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_WHOLE)
  end

  def delay_in_bars
    meter = leader_position.meter
    delay / (meter.counts_per_bar * meter.count_unit.fraction)
  end

  def transposition_direction
    leader_note, follower_note = level_pair
    DIRECTIONS.fetch(follower_note.pitch <=> leader_note.pitch)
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

  def kind = real? ? :real : :free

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

  Agreement = Data.define(:steps, :span, :exact)

  def move_pairs
    line = HeadMusic::Analysis::ImitationFinder::Line
    line.moves(@leader_line_notes).zip(line.moves(@follower_line_notes))
  end

  def agreement(leader_move, follower_move)
    sign = inverted? ? -1 : 1
    steps = follower_move.steps == sign * leader_move.steps
    span = follower_move.span == leader_move.span * duration_scale
    Agreement.new(steps: steps, span: span, exact: steps && span && follower_move.semitones == sign * leader_move.semitones)
  end

  def share(aspect)
    @agreements.count(&aspect).fdiv(@agreements.length)
  end

  # The notes at the first move the follower keeps whole, so a tonal answer
  # reports the level of its body and not of its changed head.
  def level_pair
    index = @agreements.index { |agreement| agreement.steps && agreement.span } || 0
    [leader_notes[index], follower_notes[index]]
  end
end
