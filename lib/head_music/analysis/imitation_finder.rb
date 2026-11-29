# A module for musical analysis
module HeadMusic::Analysis; end

# Finds where one voice of a flow imitates another: a passage restated later
# in another voice, at any transposition and after any delay, unchanged,
# inverted, augmented, or diminished.
#
# Each voice is reduced to its moves (diatonic steps and the time to the next
# note), and one line is slid along the other; a stretch where the moves agree
# is an imitation. A changed note is bridged when the passage agrees on both
# sides of it, and a changed note at the follower's entry (a tonal answer) is
# taken into the passage.
#
# Retrograde is not supported: in a crab canon neither voice leads, so there
# is no delay to report.
class HeadMusic::Analysis::ImitationFinder
  # The shortest length at which the cantus firmus exercises of the species
  # literature, where nothing is imitated on purpose, stop showing an
  # imitation that matches in full by chance. See
  # imitation_finder_corpus_spec.rb.
  MINIMUM_NOTES = 6
  SMALLEST_MINIMUM = 3
  TRANSFORMATIONS = %i[none inversion].freeze
  DURATION_SCALES = [1, 2, Rational(1, 2)].freeze

  attr_reader :flow, :minimum_notes, :transformations, :duration_scales

  def initialize(flow, minimum_notes: MINIMUM_NOTES, transformations: TRANSFORMATIONS, duration_scales: DURATION_SCALES)
    @flow = flow
    @minimum_notes = minimum_notes
    @transformations = Array(transformations).map(&:to_sym)
    @duration_scales = Array(duration_scales)
    validate!
    @lines = {}.compare_by_identity
  end

  # One imitation per follower passage: the longest, then the unchanged one,
  # then the one that follows soonest.
  def imitations
    @imitations ||= preferred(candidates).sort_by { |imitation| [imitation.follower_position, imitation.leader_position] }.freeze
  end

  # Every maximal match between every ordered pair of different voices.
  def candidates
    @candidates ||= flow.voices.permutation(2).flat_map { |leader, follower| between(leader, follower) }.freeze
  end

  # Every maximal match where the follower restates the leader. The same
  # voice twice finds where it restates itself.
  def between(leader, follower)
    lines = [leader, follower].map { |voice| line_for(voice) }
    Matcher.new(*lines, minimum_notes: minimum_notes, transformations: transformations, duration_scales: duration_scales).imitations
  end

  # The voice as the matcher reads it, one line per voice.
  def line_for(voice)
    @lines[voice] ||= Line.new(voice, meter_scale)
  end

  private

  def validate!
    unsupported = transformations - TRANSFORMATIONS
    if unsupported.any?
      raise ArgumentError, "ImitationFinder does not yet support #{unsupported.join(", ")}; supported: #{TRANSFORMATIONS.join(", ")}"
    end
    unless minimum_notes.is_a?(Integer) && minimum_notes >= SMALLEST_MINIMUM
      raise ArgumentError, "minimum_notes: must be an Integer of at least #{SMALLEST_MINIMUM}"
    end
    return if duration_scales.all? { |scale| scale.is_a?(Numeric) && scale.real? && scale.positive? }

    raise ArgumentError, "duration_scales: must be positive numbers"
  end

  def meter_scale
    @meter_scale ||= HeadMusic::Time::MeterScale.new(flow.conductor.meter_map)
  end

  def preferred(candidates)
    voice_order = flow.voices
    ranked = candidates.sort_by do |imitation|
      [-imitation.length, imitation.unchanged? ? 0 : 1, imitation.delay, voice_order.index(imitation.leader)]
    end
    ranked.each_with_object([]) do |imitation, kept|
      kept << imitation unless kept.any? { |other| covers?(other, imitation) }
    end
  end

  def covers?(other, imitation)
    other.follower.equal?(imitation.follower) &&
      other.follower_index <= imitation.follower_index &&
      other.follower_end_index >= imitation.follower_end_index
  end
end
