# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# The close of an eighteenth-century two-voice passage. "To be convincing in
# this style, authentic cadences must imply one of the following harmonic
# successions", each ending V I, and "the dominant chord is always employed
# in root position" (Kennan, p. 27).
#
# The lower voice moves from the fifth degree to the tonic. The upper voice
# arrives on the tonic with it, by step from the second degree or by half
# step from the leading tone, either of them sounding over the fifth degree.
# An anticipation of the tonic may come between. After the arrival there are
# only notes of the tonic triad, and both voices end on the tonic.
class HeadMusic::Style::Guidelines::AuthenticCadence < HeadMusic::Style::Guideline
  UNRAISED_VIOLATION_KEY = "guidelines.authentic_cadence.violations.unraised"
  DOMINANT_DEGREE = 5
  TONIC_TRIAD_DEGREES = [1, 3, 5].freeze

  scope :texture

  def self.violation_keys(config = {})
    super + [UNRAISED_VIOLATION_KEY]
  end

  def marks
    return [] if !pair_sounds? || cadence?

    HeadMusic::Style::Mark.for_all(notes.last(2) + companion.notes.last(2))
  end

  # Two ways to fail: no authentic cadence at all, or one whose leading tone
  # stands a whole step below the tonic.
  def violation_key
    return UNRAISED_VIOLATION_KEY if pair_sounds? && !cadence? && cadence?(unraised: true)

    self.class.violation_key
  end

  private

  def bass
    companion_below? ? companion : voice
  end

  def treble
    companion_below? ? voice : companion
  end

  # By the pair alone, so a third voice cannot decide it. Where the two never
  # sound apart and share a lowest pitch, each asker takes itself for the
  # bass; no cadence is possible there, since the approach must sound against
  # the fifth degree.
  def companion_below?
    return @companion_below if defined?(@companion_below)

    @companion_below = (placement_of(companion) || (companion.lowest_pitch <=> lowest_pitch)) == -1
  end

  def cadence?(unraised: false)
    [bass, treble].all? { |line| tonic?(line.notes.last) } &&
      bass.notes.each_cons(2).reverse_each.any? { |dominant, arrival| cadence_at?(dominant, arrival, unraised) }
  end

  def cadence_at?(dominant, arrival, unraised)
    return false unless degree(dominant) == DOMINANT_DEGREE && tonic?(arrival)

    goal = treble.notes.detect { |note| note.position == arrival.position }
    !goal.nil? && tonic?(goal) && led_into?(goal, unraised) && only_tonic_triad_after?(goal)
  end

  def led_into?(goal, unraised)
    approach = approach_to(goal)
    !approach.nil? && over_the_dominant?(approach) && leads_to_tonic?(approach, goal, unraised)
  end

  # The note before the arrival, or the one before that where the tonic is
  # anticipated.
  def approach_to(goal)
    earlier = treble.notes.take_while { |note| note.position < goal.position }.last(2)
    (earlier.last&.pitch == goal.pitch) ? earlier.first : earlier.last
  end

  def over_the_dominant?(approach)
    bass.notes_during(approach).any? { |note| degree(note) == DOMINANT_DEGREE }
  end

  def leads_to_tonic?(approach, goal, unraised)
    interval = HeadMusic::Analysis::MelodicInterval.new(approach, goal)
    interval.step? && (interval.descending? || unraised || interval.minor?)
  end

  def only_tonic_triad_after?(goal)
    [bass, treble].flat_map(&:notes)
      .select { |note| note.position > goal.position }
      .all? { |note| TONIC_TRIAD_DEGREES.include?(degree(note)) }
  end

  def degree(note)
    scale_degree(note).degree
  end
end
