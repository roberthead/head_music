# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# An opening in imitation: one voice begins alone, and the other enters with
# the same opening after a delay while the first keeps going. Either voice
# may lead, and both are marked alike.
#
# "The opening" has no fixed end. Of the imitations between the two voices,
# the one graded is the one that scores best, and every note its passage
# begins late costs it a penalty factor, counted in whichever voice has
# played more, so an imitation between the two entries counts in full and
# one that first appears late counts for little. A loose imitation, a short one, and one under
# which the leader falls silent each lower the grade in proportion.
#
# Configured with offset:, kind:, transposition:, and changes:, as
# ImitationSettings reads them. By default any delay and any kind will do,
# at the unison, octave, fifth, or fourth, with the opening unchanged.
class HeadMusic::Style::Guidelines::ImitativeOpening < HeadMusic::Style::Guideline
  DEFAULT_TRANSPOSITIONS = [1, 4, 5, 8].freeze
  KINDS = HeadMusic::Style::Guideline::ImitationSettings::KINDS
  DEFAULT_CHANGES = [].freeze
  SETTING_NAMES = %i[offset kind transposition changes].freeze
  # Shorter than the finder's own minimum, so a brief imitation at the entry
  # is a near miss and not an absence.
  MINIMUM_NOTES = 4
  FULL_LENGTH = HeadMusic::Analysis::ImitationFinder::MINIMUM_NOTES
  VIOLATIONS = %w[default loose silent_leader missed_offset missed_kind missed_transposition missed_changes].freeze

  # One imitation read as an opening: how closely it follows, and how nearly
  # it gives what the settings ask for.
  Reading = Data.define(:imitation, :closeness, :fit) do
    def score = closeness * fit
  end

  def self.with(offset: nil, kind: nil, transposition: DEFAULT_TRANSPOSITIONS, changes: DEFAULT_CHANGES, **options)
    super(**settings(offset: offset, kind: kind, transposition: transposition, changes: changes).to_h, **options)
  end

  def self.settings(transposition: DEFAULT_TRANSPOSITIONS, changes: DEFAULT_CHANGES, **options)
    HeadMusic::Style::Guideline::ImitationSettings.new(transposition: transposition, changes: changes, **options)
  end

  def self.violation_keys(_config = {})
    VIOLATIONS.map { |violation| "guidelines.#{template_key}.violations.#{violation}" }
  end

  def self.template_values(_config) = {}

  def marks
    return [] unless gradable? && score < 1

    HeadMusic::Style::Mark.for_all(marked_notes, fitness: score)
  end

  # Four ways to fail: no imitation, one that follows loosely or late, one
  # under which the leader falls silent, and one that follows well but not
  # as the settings ask, which names the setting it misses furthest.
  def violation_key
    "guidelines.#{self.class.template_key}.violations.#{violation}"
  end

  private

  def violation
    return "default" unless gradable? && opening
    return "silent_leader" if continuation(opening.imitation) < following(opening.imitation)
    return "loose" if opening.closeness < 1

    "missed_#{settings.furthest_miss(opening.imitation)}"
  end

  def companion
    cantus_firmus
  end

  def gradable?
    notes.any? && companion&.notes&.any?
  end

  def score
    opening ? opening.score : 0
  end

  def opening
    return @opening if defined?(@opening)

    @opening = readings.max_by(&:score)
  end

  def readings
    finder = HeadMusic::Analysis::ImitationFinder.new(flow, minimum_notes: MINIMUM_NOTES)
    imitations = finder.between(voice, companion) + finder.between(companion, voice)
    imitations.map { |imitation| Reading.new(imitation: imitation, closeness: closeness(imitation), fit: settings.fit(imitation)) }
  end

  def settings
    @settings ||= self.class.settings(**options.slice(*SETTING_NAMES))
  end

  def closeness(imitation)
    following(imitation) * continuation(imitation)
  end

  def following(imitation)
    faithfulness(imitation) * length_share(imitation) * lead_in(imitation)
  end

  # A tonal answer changes its head because it should. Where a real answer
  # was asked for, the setting charges every move that is not exact, which
  # takes in every move the match would charge.
  def faithfulness(imitation)
    (imitation.tonal? || settings.kind == :real) ? 1 : imitation.match
  end

  def length_share(imitation)
    [imitation.length.fdiv(FULL_LENGTH), 1].min
  end

  def lead_in(imitation)
    HeadMusic::PENALTY_FACTOR**[imitation.leader_index, imitation.follower_index].max
  end

  def continuation(imitation)
    sounding = imitation.leader.notes.any? do |note|
      note.position < imitation.follower_end_position && note.next_position > imitation.follower_position
    end
    sounding ? 1 : HeadMusic::PENALTY_FACTOR
  end

  def marked_notes
    return notes.first(FULL_LENGTH) unless opening

    imitation = opening.imitation
    imitation.leader.equal?(voice) ? imitation.leader_notes : imitation.follower_notes
  end
end
