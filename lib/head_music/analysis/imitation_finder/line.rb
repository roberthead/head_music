# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::ImitationFinder
  # A voice reduced to what imitation compares: its pitched notes by onset,
  # and the moves between them. A note owns the silence after it, so a note
  # followed by a rest reads as the same note held.
  class Line
    Note = Data.define(:voice_event, :index, :onset, :span, :entry) do
      delegate :pitch, :position, :next_position, to: :voice_event
    end

    Move = Data.define(:steps, :semitones, :span)

    attr_reader :voice, :notes

    def self.moves(notes)
      notes.each_cons(2).map do |from, to|
        Move.new(steps: from.pitch.steps_to(to.pitch), semitones: to.pitch.to_i - from.pitch.to_i, span: from.span)
      end
    end

    def initialize(voice, meter_scale)
      @voice = voice
      @notes = build_notes(voice.notes, meter_scale).freeze
    end

    def moves
      @moves ||= self.class.moves(notes).freeze
    end

    private

    def build_notes(events, meter_scale)
      onsets = events.map { |event| meter_scale.subticks_at(event.position) }
      ends = events.map { |event| meter_scale.subticks_at(event.next_position) }
      events.each_with_index.map do |event, index|
        Note.new(
          voice_event: event,
          index: index,
          onset: onsets[index],
          span: onsets.fetch(index + 1, ends[index]) - onsets[index],
          entry: index.zero? || ends[index - 1] < onsets[index]
        )
      end
    end
  end
end
