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

    # Every note that sounds, and where each begins and ends in whole notes
    # on the beats' clock.
    delegate :notes, :onset_of, :finish_of, to: :spans

    # +voices:+ narrows the notes to those of some of the flow's voices.
    def initialize(flow, voices: nil)
      @flow = flow
      @voices = voices
    end

    # The beat a position falls in, or nil before the first and after the last.
    def at(position)
      position = HeadMusic::Content::Position.get(flow, position)
      beat = beats.bsearch { |candidate| candidate.next_position > position }
      beat if beat && beat.position <= position
    end

    # The notes sounding in a beat, voice by voice in the flow's order, each
    # voice's in the order they begin.
    def notes_in(beat)
      sounding[beat.index]
    end

    def notes_of(voice, beat)
      notes_in(beat).select { |note| note.voice.equal?(voice) }
    end

    private

    def beats
      @beats ||= begin
        bars = spans.bar_starts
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
        next if onset + length <= start || onset >= (next_start || spans.finish)

        count = beat * counts + 1
        [flow.position(bar_number, count, 0), flow.position(bar_number, count + counts, 0), onset, onset + length, meter.beat_strength(count)]
      end
    end

    def sounding
      @sounding ||= spans.overlapping(beats)
    end

    def spans
      @spans ||= Spans.new(flow, voices: @voices)
    end
  end
end
