# A module for musical content
module HeadMusic::Content; end

# The dynamic events of a voice or a part, kept in position order as the
# timeline's points are. Unlike the meter and tempo maps, a second event at a
# position raises rather than replacing the first, because two dynamics at one
# instant are almost always a mistake.
class HeadMusic::Content::DynamicEvents < HeadMusic::Content::Flow::TimelineSpans
  def initialize(flow)
    super("dynamic")
    @flow = flow
  end

  def place(position, level)
    add(HeadMusic::Content::DynamicEvent.new(@flow, position, level))
  end

  # The latest event at or before the position, or nil.
  alias_method :latest_at, :latest_at_or_before

  private

  def overlap_message(dynamic_event, _placed)
    "a dynamic is already placed at #{dynamic_event.position}"
  end
end
