module HeadMusic::Notation::MEI
  # The EventRecord of each Pending once its voice is placed, made once, and
  # the records made of the notes and chords that start at a position.
  class EventRecords
    def initialize(score, bar_map, parts, voices)
      @score = score
      @bar_map = bar_map
      @parts = parts
      @voices = voices
      @records = {}.compare_by_identity
    end

    def [](pending)
      @records[pending] ||= build(pending)
    end

    def starting_at(position)
      starts.fetch(position.to_a, [])
    end

    private

    def build(pending)
      grace = pending.grace
      event = grace ? grace.event : pending.event
      voice = @voices[pending.track]
      voice_event, onset = event&.placement(voice, @bar_map)
      grace_index = grace&.index_before(voice_event)
      EventRecord.new(
        part: @parts[pending.reading], voice: voice, voice_event: (grace && grace_index.nil?) ? nil : voice_event, kind: pending.kind,
        chord_member: pending.chord_member, grace: !grace.nil?, grace_index: grace_index,
        continuation: !grace && !event&.continuation.nil?, bar_number: @bar_map.bar_number(event&.measure_index || pending.measure_index),
        onset: onset, measure: @score.measures[pending.measure_index].number, staff: pending.content.staff_number, element: pending.element
      )
    end

    def starts
      @starts ||= @records.each_value.with_object({}) do |record, starts|
        next unless record.note? && record.voice_event && !record.grace? && !record.continuation? && !record.chord_member?

        (starts[record.voice_event.position.to_a] ||= []) << record
      end
    end
  end
end
