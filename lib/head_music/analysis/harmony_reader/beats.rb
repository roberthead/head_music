class HeadMusic::Analysis::HarmonyReader
  # One beat of a flow: its place in the flow's beats, counted from 0, its
  # position and the next beat's, its span in whole notes on NoteInput's
  # clock, and the meter's strength for it (100 a downbeat, 80 another strong
  # beat, 60 the rest).
  Beat = Data.define(:index, :position, :next_position, :onset, :finish, :strength) do
    delegate :bar_number, to: :position

    def length = finish - onset

    def downbeat? = strength == 100

    def strong? = strength >= 80
  end

  # The beats of a flow, in order, and the notes sounding in each. A beat is
  # the meter's: three in 3/8, two in 6/8, three in 9/8. A pickup bar holds
  # the beats its notes fall in, a pickup shorter than a beat included, and
  # the last bar the beats that begin before the music ends. A note sounds in
  # every beat it overlaps.
  class Beats
    include Enumerable

    attr_reader :flow

    delegate :each, :length, :[], :empty?, to: :beats

    def initialize(flow)
      @flow = flow
    end

    # The beat a position falls in, or nil before the first and after the last.
    def at(position)
      position = HeadMusic::Content::Position.get(flow, position)
      following = beats.bsearch_index { |beat| beat.position > position } || beats.length
      beat = beats[following - 1] if following.positive?
      beat if beat && position < beat.next_position
    end

    # The notes sounding in a beat, voice by voice in the flow's order, each
    # voice's in the order they begin.
    def notes_in(beat)
      sounding[beat.index]
    end

    def notes_of(voice, beat)
      notes_in(beat).select { |note| note.voice.equal?(voice) }
    end

    # Where a note begins and ends, in whole notes on the beats' clock.
    def onset_of(note) = spans.fetch(note).first

    def finish_of(note) = spans.fetch(note).last

    private

    def beats
      @beats ||= begin
        bars = spans.empty? ? [] : input.bar_starts.to_a
        values = bars.each_with_index.flat_map { |(bar_number, start), index| bar_beats(bar_number, start, bars[index + 1]&.last) }
        values.each_with_index.map { |beat_values, index| Beat.new(index, *beat_values) }.freeze
      end
    end

    # A pickup bar's downbeat lies before its first sound, a whole bar before
    # the next downbeat.
    def bar_beats(bar_number, start, next_start)
      meter = flow.meter_at(bar_number)
      bar_length = Rational(meter.top_number, meter.bottom_number)
      length = bar_length / meter.beats_per_bar
      counts = meter.counts_per_bar / meter.beats_per_bar
      downbeat = (bar_number < 1 && next_start) ? next_start - bar_length : start
      (0...meter.beats_per_bar).filter_map do |beat|
        onset = downbeat + beat * length
        next if onset + length <= start || onset >= (next_start || finish)

        count = beat * counts + 1
        [flow.position(bar_number, count, 0), flow.position(bar_number, count + counts, 0), onset, onset + length, meter.beat_strength(count)]
      end
    end

    def sounding
      @sounding ||= begin
        lists = Array.new(beats.length) { [] }
        spans.each do |note, (onset, finish)|
          index = [beats.bsearch_index { |beat| beat.finish > onset } || beats.length, 0].max
          while index < beats.length && beats[index].onset < finish
            lists[index] << note
            index += 1
          end
        end
        lists.each(&:freeze).freeze
      end
    end

    # NoteInput lays the bars end to end and reads a note's place among them,
    # so the notes are found through it: each address is the path to its
    # voice event. A grace note has no length and sounds in no beat.
    def spans
      @spans ||= input.notes.each_with_index.with_object({}.compare_by_identity) do |(note, index), spans|
        _, part, _, voice, _, event, kind = input.addresses[index]
        next unless kind == "sounds"

        spans[flow.parts[part].voices[voice].voice_events[event]] ||= [note.onset, note.onset + note.duration].freeze
      end
    end

    def finish
      @finish ||= spans.each_value.map(&:last).max
    end

    def input
      @input ||= HeadMusic::Analysis::NoteInput.for(flow)
    end
  end
end
