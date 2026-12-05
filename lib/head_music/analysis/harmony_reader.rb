# A module for musical analysis
module HeadMusic::Analysis; end

# Reads the harmony a flow implies, beat by beat: an ImpliedHarmony for each
# beat, naming its chord as a RomanNumeral in the key region KeyFinder reads
# in the beat's bar.
#
# +home:+ is the key the flow is known to begin and end in, by default the
# one its signature is written for.
class HeadMusic::Analysis::HarmonyReader
  # The penalty AvoidDoubledLeadingTone measured on Bach's inventions.
  REGION_CHANGE_PENALTY = 0.5

  attr_reader :flow, :home

  def initialize(flow, home: nil)
    raise ArgumentError, "expected a Flow, got #{flow.inspect}" unless flow.is_a?(HeadMusic::Content::Flow)

    @flow = flow
    @home = home || HeadMusic::Rudiment::Key.for_signature(flow.key_signature)
  end

  # One for each beat, in order.
  def harmonies
    @harmonies ||= beats.map do |beat|
      HeadMusic::Analysis::ImpliedHarmony.new(position: beat.position, notes: beats.notes_in(beat))
    end.freeze
  end

  # The harmony of the beat a position falls in, or nil outside the music.
  def at(position)
    beat = beats.at(position)
    beat && harmonies[beat.index]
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
    region = key_regions.reverse_each.find { |candidate| candidate.bar_number <= bar_number } || key_regions.first
    region&.key
  end

  def beats
    @beats ||= Beats.new(flow)
  end
end
