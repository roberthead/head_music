# A module for musical analysis
module HeadMusic::Analysis; end

# The notes sounding together at a position, from the lowest up, each still
# belonging to its voice. Unlike a PitchCollection it keeps a unison, and it
# knows which voice is the bass at this moment and which the top.
class HeadMusic::Analysis::Simultaneity
  DOUBLINGS = [1, 8].freeze

  attr_reader :position, :notes

  # One for each moment a voice attacks a note, read in one walk along each
  # voice.
  def self.along(voices)
    HeadMusic::Analysis::Simultaneity::Walk.new(voices).simultaneities
  end

  # The notes are taken as ordered: Walk decides which of two voices in unison
  # lies below.
  def initialize(position, notes)
    @position = position
    @notes = notes.freeze
  end

  def voices
    notes.map(&:voice)
  end

  def pitches
    @pitches ||= notes.map(&:pitch)
  end

  def spellings
    @spellings ||= pitches.map(&:spelling)
  end

  def bass_note
    notes.first
  end

  def top_note
    notes.last
  end

  def inner_notes
    notes[1...-1] || []
  end

  def upper_notes
    notes.drop(1)
  end

  def note_of(voice)
    notes.detect { |note| note.voice.equal?(voice) }
  end

  def intervals_above_bass
    @intervals_above_bass ||= upper_notes.map { |note| interval_between(bass_note, note) }
  end

  # Between each two of the notes above the bass.
  def upper_intervals
    @upper_intervals ||= upper_notes.combination(2).map { |lower, higher| interval_between(lower, higher) }
  end

  def outer_interval
    @outer_interval ||= interval_between(bass_note, top_note)
  end

  def sonority
    @sonority ||= HeadMusic::Analysis::PitchCollection.new(pitches).sonority
  end

  # A chord of three different tones. With fewer it is incomplete: a tone
  # tripled, or an interval with one of its tones doubled.
  def complete?
    tones.length >= 3
  end

  def tripled?
    notes.length >= 3 && tones.one?
  end

  # The interval an incomplete chord doubles a tone of, measured from the
  # bass within an octave: the fifth of D A D.
  def parent_interval
    return unless tones.length == 2

    intervals_above_bass.detect { |interval| !DOUBLINGS.include?(interval.simple_number) }
  end

  def doubled_spellings
    spellings.tally.select { |_spelling, count| count > 1 }.keys
  end

  # Each two notes on one pitch.
  def unisons
    notes.each_cons(2).select { |lower, higher| lower.pitch == higher.pitch }
  end

  def to_s
    "#{pitches.join(" ")} at #{position}"
  end

  private

  def tones
    @tones ||= spellings.uniq
  end

  def interval_between(lower, higher)
    HeadMusic::Analysis::DiatonicInterval.new(lower.pitch, higher.pitch)
  end
end
