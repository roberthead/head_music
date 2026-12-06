# A module for musical content
module HeadMusic::Content; end

# The tuplet groups of a voice, kept in order as the timeline's spans are.
# Groups may touch but not overlap, since a group within a group would be a
# nested tuplet.
class HeadMusic::Content::TupletGroups < HeadMusic::Content::Flow::TimelineSpans
  def initialize
    super("tuplet")
  end

  # The group covering a position, from its start up to its end.
  alias_method :at, :covering

  def describe(group)
    group.to_s
  end

  private

  def overlap_message(group, overlapped)
    "nested tuplets are not supported: #{super}"
  end
end
