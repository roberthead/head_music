# A module for musical analysis
module HeadMusic::Analysis; end

# Reads the harmony a flow implies, beat by beat: an ImpliedHarmony for each
# beat, naming its chord as a RomanNumeral in the key region KeyFinder reads
# in the beat's bar.
#
# +home:+ is the key the flow is known to begin and end in, a Key or its
# name, by default the one its signature is written for. Every voice is read, and the one lowest
# on average is the bass; +voices:+ narrows the reading to some of them. A
# single voice has no bass, so its chords are in root position.
class HeadMusic::Analysis::HarmonyReader
  # Measured on Bach's fifteen inventions and the examples of
  # AvoidDoubledLeadingTone, which agree from 0.4 to 0.8. At 0.3 a two-bar
  # example changes key within itself, and at 1.0 the three bars of F♯ minor
  # in Invention No. 12 stay in A major.
  REGION_CHANGE_PENALTY = 0.5

  attr_reader :flow, :home

  def initialize(flow, home: nil, voices: nil)
    raise ArgumentError, "expected a Flow, got #{flow.inspect}" unless flow.is_a?(HeadMusic::Content::Flow)

    @flow = flow
    @voices = voices
    @home = home ? HeadMusic::Rudiment::Key.get(home) : HeadMusic::Rudiment::Key.for_signature(flow.key_signature)
    raise ArgumentError, "home: must be a major or minor Key or its name, not #{home.inspect}" unless @home.tonic_spelling
  end

  # One for each beat, in order.
  def harmonies
    @harmonies ||= begin
      names = Names.new(evidence, keys)
      beats.zip(Readings.new(evidence, keys).to_a).map { |beat, reading| names.harmony(beat, reading) }.freeze
    end
  end

  # The harmony of the beat a position falls in, or nil outside the music.
  def at(position)
    beat = beats.at(position)
    beat && harmonies[beat.index]
  end

  # The harmonies within so many beats of a harmony's, in order, itself
  # among them.
  def around(harmony, reach = 1)
    index = beats.at(harmony.position).index
    harmonies[[index - reach, 0].max..index + reach]
  end

  def key_regions
    @key_regions ||= HeadMusic::Analysis::KeyFinder.new(
      flow, home: home, change_penalty: REGION_CHANGE_PENALTY, window: 0
    ).regions
  end

  # The key in force in a bar, given its number or a position in it, or nil
  # when nothing sounds.
  def key_at(position_or_bar_number)
    bar_number = position_or_bar_number.is_a?(Integer) ? position_or_bar_number : HeadMusic::Content::Position.get(flow, position_or_bar_number).bar_number
    following = key_regions.bsearch_index { |region| region.bar_number > bar_number } || key_regions.length
    key_regions[[following - 1, 0].max]&.key
  end

  def beats
    @beats ||= Beats.new(flow, voices: @voices)
  end

  private

  def evidence
    @evidence ||= Evidence.new(beats)
  end

  def keys
    @keys ||= Hash.new { |keys, bar_number| keys[bar_number] = key_at(bar_number) }
  end
end
