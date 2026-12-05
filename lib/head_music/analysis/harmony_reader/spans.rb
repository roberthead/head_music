class HeadMusic::Analysis::HarmonyReader
  # Where each note of a flow begins and ends, in whole notes from the start.
  # NoteInput lays the bars end to end and reads a note's place among them,
  # so the notes are found through it: each address is the path to its voice
  # event. A grace note has no length and so no span.
  class Spans
    # +voices:+ narrows the notes to those of some of the flow's voices.
    def initialize(flow, voices: nil)
      @flow = flow
      @voices = voices
    end

    def notes = spans.keys

    def onset_of(note) = spans.fetch(note).first

    def finish_of(note) = spans.fetch(note).last

    # Where the last note ends.
    def finish
      @finish ||= spans.each_value.map(&:last).max
    end

    # Each bar's number and where it starts; none when nothing sounds.
    def bar_starts
      spans.empty? ? [] : input.bar_starts.to_a
    end

    # For each beat, the notes that overlap it, voice by voice in the flow's
    # order, each voice's in the order they begin.
    def overlapping(beats)
      lists = Array.new(beats.length) { [] }
      spans.each do |note, (onset, finish)|
        first = beats.bsearch_index { |beat| beat.finish > onset } || beats.length
        last = beats.bsearch_index { |beat| beat.onset >= finish } || beats.length
        (first...last).each { |index| lists[index] << note }
      end
      lists.each(&:freeze).freeze
    end

    private

    def spans
      @spans ||= input.notes.each_with_index.with_object({}.compare_by_identity) do |(note, index), spans|
        voice_event = voice_event_at(input.addresses[index])
        spans[voice_event] ||= [note.onset, note.onset + note.duration].freeze if voice_event
      end
    end

    def voice_event_at(address)
      _, part, _, voice, _, event, kind = address
      return unless kind == "sounds"

      voice = @flow.parts[part].voices[voice]
      voice.voice_events[event] if @voices.nil? || @voices.include?(voice)
    end

    def input
      @input ||= HeadMusic::Analysis::NoteInput.for(@flow)
    end
  end
end
