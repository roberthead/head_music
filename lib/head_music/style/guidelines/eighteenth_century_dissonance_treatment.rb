# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Dissonance between two voices in eighteenth-century free counterpoint
# (Kennan, pp. 30, 40, 42, 68). On any beat it is a fault only when neither
# voice explains it: by stepping to a consonance; as an escape tone off the
# strong beat, an anticipation weaker than its note, or a changing tone; or as
# a suspension whose resolution is delayed no further than the second strong
# beat. Then every voice that attacked into it is marked, and a note held
# into it from a weaker beat.
#
# A tritone is never a dissonance here, though a phrase that stops on one has
# resolved nothing (p. 20). Nor, off the strong beat, is a fourth, minor
# seventh, or major second between notes each reached and left by leap
# (pp. 32, 44). A rest ends a phrase, and no figure reaches across one.
class HeadMusic::Style::Guidelines::EighteenthCenturyDissonanceTreatment < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::VoicePairDissonance

  ESSENTIAL_INTERVALS = {4 => :perfect?, 7 => :minor?, 2 => :major?}.freeze
  PARALLEL_FAULTS = [2, 7].freeze
  BARS_PER_FULL_PENALTY = 10

  protected

  # A long piece is not sunk by its length alone: past ten bars a fault costs
  # in proportion to the bars it is found in.
  def fitness_denominator
    bars = voices.flat_map(&:notes).map { |note| note.position.bar_number }
    (bars.max - bars.min + 1).fdiv(BARS_PER_FULL_PENALTY)
  end

  private

  def faults_at(position)
    sounding = sounding_notes(position)
    return [] if essential_interval?(sounding, position) || sounding.any? { |note| treated?(note, position) }

    sounding.select { |note| note.position == position || note.position.strength < position.strength }
  end

  def treated?(note, position)
    (figures_for(note).resolved_by_step?(note) && !parallel_dissonance_follows?(position)) ||
      (note.position == position && ornamental?(note)) ||
      (suspended?(note, position) && delayed_resolution?(note, position))
  end

  # Two voices moving on together into another second or seventh resolve
  # nothing, though each steps on to a consonance after it: the interval
  # neither "resolves to a harmony note" nor "becomes harmonic itself as the
  # other voice moves" (Kennan, p. 30). Voices passing at once "must at all
  # times be consonant with each other" (Salzer and Schachter, Counterpoint in
  # Composition, p. 332).
  def parallel_dissonance_follows?(position)
    onward = next_moment[position.to_s]
    return false unless onward && sounding_notes(onward).all? { |note| note.position == onward }

    interval = interval_at(position)
    PARALLEL_FAULTS.include?(interval.simple_number) && interval.number == interval_at(onward).number
  end

  def interval_at(position)
    HeadMusic::Analysis::HarmonicInterval.new(voice, companion, position)
  end

  def next_moment
    @next_moment ||= positions.each_cons(2).to_h { |earlier, later| [earlier.to_s, later] }
  end

  def ornamental?(note)
    figures = figures_for(note)
    weak_escape_tone?(figures, note) || weak_anticipation?(figures, note) || figures.double_neighbor_member?(note)
  end

  def weak_escape_tone?(figures, note)
    !note.position.strong? && figures.escape_tone?(note)
  end

  # A note struck again arrives from nowhere and anticipates nothing.
  def weak_anticipation?(figures, note)
    figures.anticipation?(note) && preceding(note)&.pitch != note.pitch &&
      note.position.strength < following(note).position.strength
  end

  def suspended?(note, position)
    return true if note.position < position

    prepared = preceding(note)
    !prepared.nil? && prepared.pitch == note.pitch && consonant_note?(prepared)
  end

  def delayed_resolution?(note, position)
    notes_within_two_strong_beats(phrase_of(note), note, position)
      .any? { |later| step_between?(note, later) && consonant_note?(later) }
  end

  def essential_interval?(sounding, position)
    return false if position.strong? || sounding.any? { |note| !leapt_to_and_from?(note) }

    interval = HeadMusic::Analysis::DiatonicInterval.new(*sounding.map(&:pitch).sort)
    quality = ESSENTIAL_INTERVALS[interval.simple_number]
    !quality.nil? && interval.public_send(quality)
  end

  # A note struck again is reached as its first sounding was and left as its
  # last is. A missing neighbor is not a step.
  def leapt_to_and_from?(note)
    [:preceding, :following].none? { |side| step_between?(note, beyond_repetition(note, side)) }
  end

  def beyond_repetition(note, side)
    neighbor = send(side, note)
    neighbor = send(side, neighbor) while neighbor && neighbor.pitch == note.pitch
    neighbor
  end

  def step_between?(first, second)
    !second.nil? && HeadMusic::Analysis::MelodicInterval.new(first, second).step?
  end

  # The tritone implies the dominant seventh and resolves like a consonance.
  def dissonant_interval?(interval)
    super && !tritone?(interval)
  end

  def tritone?(interval)
    (interval.simple_number == 4 && interval.augmented?) || (interval.simple_number == 5 && interval.diminished?)
  end

  def stopped_tritone?(note)
    following(note).nil? && tritone?(interval_at(note.position))
  end

  def figures_for(note)
    phrase = phrase_of(note)
    @figures ||= {}.compare_by_identity
    @figures[phrase] ||= HeadMusic::Style::Guideline::DissonanceFigures.new(
      notes: phrase,
      melodic_intervals: phrase.each_cons(2).map { |pair| HeadMusic::Analysis::MelodicInterval.new(*pair) },
      dissonant: ->(candidate) { !consonant_note?(candidate) || stopped_tritone?(candidate) }
    )
  end

  def phrase_of(note)
    phrases_for(note).phrase_of(note)
  end

  def preceding(note)
    phrases_for(note).preceding(note)
  end

  def following(note)
    phrases_for(note).following(note)
  end

  def phrases_for(note)
    @phrases ||= {}
    @phrases[note.voice] ||= HeadMusic::Style::Guideline::Phrases.new(note.voice.notes)
  end
end
