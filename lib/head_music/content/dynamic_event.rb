# A module for musical content
module HeadMusic::Content; end

# A dynamic event puts a dynamic level, such as p or ff, in force at a
# position. It takes no time, so it is kept apart from the voice events that
# fill a voice, and it may fall anywhere, even under a held note or a rest.
class HeadMusic::Content::DynamicEvent
  include HeadMusic::Content::Inspection

  attr_reader :flow, :position, :level

  delegate :name_key, to: :level

  # A point, so it begins and ends at its position.
  alias_method :from, :position
  alias_method :to, :position

  def initialize(flow, position, level)
    @flow = flow
    @level = level_for(level)
    @position = HeadMusic::Content::Position.for_flow(flow, position)
  end

  def to_s
    "#{name_key} at #{position}"
  end

  def to_h
    {"position" => position.to_s, "level" => name_key}
  end

  private

  def level_for(identifier)
    HeadMusic::Rudiment::Dynamic.fetch(identifier, kind: "level", hint: "set it as a note event's note_dynamic")
  end
end
