# A module for musical content
module HeadMusic::Content; end

# A flow is a continuous span of music with its own timeline: a movement, a
# song, a cue, or a single exercise. Its project is optional, so a flow may
# stand alone; containment below is not: every voice is in a part, and every
# part is in a flow.
class HeadMusic::Content::Flow
  include HeadMusic::Content::Inspection

  SCHEMA_VERSION = 5
  DEFAULT_NAME = "Composition"

  attr_reader :name, :parts, :origin, :comments, :timeline
  attr_accessor :project

  # The catalog identity this flow is one notation of, and the publication it
  # was taken from. Both optional: a parsed snippet cites neither.
  attr_accessor :work, :source

  delegate :meter_at, :bar_length, :key_signature_at, :tempo_at, to: :timeline
  delegate :meter_changes, :key_signature_changes, :tempo_changes, :meter_change_at, :tempo_change_at, to: :timeline
  delegate :remove_meter_change, :remove_key_signature_change, :remove_tempo_change, to: :timeline
  delegate :tempo_ramps, :a_tempos, :fermatas, to: :timeline

  def self.from_h(hash)
    HashDeserializer.new(hash).flow
  end

  def self.from_json(json)
    from_h(JSON.parse(json))
  end

  def self.from_v4_h(hash)
    from_h(V4Upgrade.flow(hash))
  end

  def initialize(
    name: nil, key_signature: nil, meter: nil, tempo: nil,
    composer: nil, origin: nil, comments: nil, work: nil, source: nil
  )
    ensure_attributes(name, key_signature, meter, tempo)
    @composer = composer
    @origin = origin
    @work = from_h_if_hash(HeadMusic::Content::Work, work)
    @source = from_h_if_hash(HeadMusic::Content::Publication, source)
    @parts = []
    @bars = Bars.new(self)
    @comments = Array(comments).map { |text| HeadMusic::Content::Comment.new(self, text) }
  end

  # The cited work's composer wins over the authored string, which stays as the
  # fallback for the parsed documents that have a name but no work.
  def composer
    work&.composer || @composer
  end

  def voices
    parts.flat_map(&:voices)
  end

  def add_part(player: nil, instrument: nil, staff_system: nil)
    HeadMusic::Content::Part
      .new(flow: self, player: player, instrument: instrument, staff_system: staff_system)
      .tap { |part| @parts << part }
  end

  # A voice of its own, in a part of its own. One part per voice is the shape
  # counterpoint wants, and the shape every reader produces on import.
  def add_voice(role: nil)
    add_part.add_voice(role: role)
  end

  def add_comment(text, position = nil)
    @comments << HeadMusic::Content::Comment.new(self, text, position)
    @comments.last
  end

  def position(code_or_bar, count = nil, tick = nil, subtick = nil)
    HeadMusic::Content::Position.new(self, code_or_bar, count, tick, subtick)
  end

  # The position +offset+ of a whole note into a bar; see Position#offset_in_bar.
  def position_at(bar_number, offset)
    meter = meter_at(bar_number)
    count, count_part = (offset * meter.bottom_number).divmod(1)
    tick, tick_part = (count_part * meter.ticks_per_count).divmod(1)
    position(bar_number, count + 1, tick, (tick_part * HeadMusic::Time::SUBTICKS_PER_TICK).round)
  end

  # The opening signature, meter, and tempo are the timeline's, so a change at
  # bar 1 is a change like any other rather than a rewrite of the flow's own
  # attributes.
  def key_signature
    timeline.opening_key_signature_event.key_signature
  end

  def meter
    timeline.opening_meter
  end

  def tempo
    timeline.opening_tempo
  end

  # The key signature authored in a bar, as distinct from the one in force
  # there. Nil in a bar nothing was authored in.
  def key_signature_change_at(bar_number)
    timeline.key_signature_change_at(bar_number)&.key_signature
  end

  def bars(last = latest_bar_number)
    @bars.span([earliest_bar_number, last].min, last)
  end

  # Allocating the bar as well as recording the change is what pulls the bar
  # range back to a pickup bar that no voice places into -- which is what makes
  # MusicXML mark it implicit.
  def change_key_signature(bar_number, key_signature, tonal_context: nil)
    allocate_downbeat(bar_number)
    timeline.change_key_signature(bar_number, key_signature, tonal_context: tonal_context)
  end

  def change_meter(bar_number, meter)
    allocate_downbeat(bar_number)
    timeline.change_meter(bar_number, meter)
  end

  def change_tempo(bar_number, tempo)
    allocate_downbeat(bar_number)
    timeline.change_tempo(bar_number, tempo)
  end

  # Ramps, "a tempo" points, and fermatas may fall in the middle of a bar, so
  # they take positions, or codes for them, and allocate the bars they reach.
  def add_tempo_ramp(from:, to:, to_tempo: nil, text: nil)
    from = position_in_flow(from)
    to = position_in_flow(to)
    allocate_through(from, to)
    timeline.add_tempo_ramp(from: from, to: to, to_tempo: to_tempo, text: text)
  end

  def add_a_tempo(position, text: "a tempo")
    position = position_in_flow(position)
    bars(position.bar_number)
    timeline.add_a_tempo(position, text: text)
  end

  # A fermata holds a rhythmic value's span from its position, or else runs
  # to a later position.
  def add_fermata(position, span = nil, to: nil, stretch: HeadMusic::Time::Fermata::DEFAULT_STRETCH)
    raise ArgumentError, "a fermata takes either a span or a to: position, not both" if span && to
    raise ArgumentError, "a fermata takes a span or a to: position" unless span || to

    from = position_in_flow(position)
    to = span ? from + span : position_in_flow(to)
    allocate_through(from, to)
    timeline.add_fermata(from: from, to: to, stretch: stretch)
  end

  def remove_tempo_ramp(from)
    timeline.remove_tempo_ramp(position_in_flow(from))
  end

  def remove_a_tempo(position)
    timeline.remove_a_tempo(position_in_flow(position))
  end

  def remove_fermata(from)
    timeline.remove_fermata(position_in_flow(from))
  end

  # The tempo sounding at a position, interpolated inside a ramp, where
  # #tempo_at answers the tempo as written.
  def sounding_tempo_at(position)
    conductor.tempo_at(position_in_flow(position))
  end

  # Built afresh on each call, with clock zero at the downbeat of the earliest
  # bar, pickup included.
  def conductor
    timeline.conductor(earliest_bar_number)
  end

  def meter_scale
    timeline.meter_scale(earliest_bar_number)
  end

  # Bars can be allocated below the voices' earliest bar (e.g. a key or meter
  # change in a pickup bar), so the earliest bar reflects those allocations too.
  def earliest_bar_number
    [*voices.map(&:earliest_bar_number), @bars.first_number, 1].compact.min
  end

  def latest_bar_number
    [*voices.map(&:latest_bar_number), 1].max
  end

  # The bar the music ends in, past the latest bar when the last note is tied
  # across a barline.
  def last_sounding_bar_number
    [latest_bar_number, *voices.filter_map { |voice| voice.last_voice_event&.next_position&.ending_bar_number }].max
  end

  # Where the last written bar ends, which a hairpin may end on though no
  # bar is written after it.
  def final_barline_position
    position(last_sounding_bar_number + 1, 1, 0)
  end

  # Allocates only this bar, unlike #bars, which fills in every bar before it.
  def bar(number)
    @bars.span(number, number).first
  end

  # The last bar carrying repeat structure or a marking, which a flow with no
  # voices past it still plays through.
  def last_marked_bar_number
    @bars.last_marked_number
  end

  def performance_order
    PerformanceOrder.new(self).bars
  end

  def cantus_firmus_voice
    voices.detect(&:cantus_firmus?)
  end

  def counterpoint_voice
    voices.reject(&:cantus_firmus?).first
  end

  def to_s
    "#{name} — #{voices.count} #{"voice".pluralize(voices.count)}"
  end

  def to_abc(**options)
    HeadMusic::Notation::ABC.render(self, **options)
  end

  def to_musicxml
    HeadMusic::Notation::MusicXML.render(self)
  end

  def to_lilypond(**options)
    HeadMusic::Notation::LilyPond.render(self, **options)
  end

  def to_kern(**options)
    HeadMusic::Notation::Kern.render(self, **options)
  end

  def to_mei(**options)
    HeadMusic::Notation::MEI.render(self, **options)
  end

  def to_midi(**options)
    HeadMusic::MIDI.render(self, **options)
  end

  def to_h
    HashSerializer.new(self, @bars).to_h
  end

  def timeline_to_h
    timeline.to_h
  end

  def to_json(*_args)
    to_h.to_json
  end

  private

  # Checked before allocating, since allocating needs a bar number.
  def allocate_downbeat(bar_number)
    Timeline.ensure_downbeat!(bar_number)
    bars(bar_number)
  end

  def allocate_through(from, to)
    bars([from.bar_number, to.ending_bar_number].max)
  end

  def position_in_flow(position)
    HeadMusic::Content::Position.for_flow(self, position)
  end

  def from_h_if_hash(klass, value)
    value.is_a?(Hash) ? klass.from_h(value) : value
  end

  def ensure_attributes(name, key_signature, meter, tempo)
    @name = name || DEFAULT_NAME
    @timeline = Timeline.new(key_signature: key_signature, meter: meter, tempo: tempo)
  end
end
