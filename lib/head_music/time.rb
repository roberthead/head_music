# frozen_string_literal: true

module HeadMusic
  # The Time module provides classes and methods to handle representations
  # of musical time and its relationship to clock time and SMPTE Time Code.
  #
  # This module enables synchronization between three time representations:
  # - Clock time: elapsed nanoseconds (source of truth)
  # - Musical position: bars:beats:ticks:subticks notation
  # - SMPTE timecode: hours:minutes:seconds:frames for video/audio sync
  #
  # @example Converting between time representations
  #   conductor = HeadMusic::Time::Conductor.new
  #   clock_pos = HeadMusic::Time::ClockPosition.new(1_000_000_000) # 1 second
  #   musical_pos = conductor.clock_to_musical(clock_pos)
  module Time
    # Ticks per quarter note value (MIDI standard).
    #
    # Aliased rather than redeclared: a second literal 960 is a second thing to
    # keep in step, and the two modules resolve the same ticks.
    PPQN = PULSES_PER_QUARTER_NOTE = HeadMusic::Rudiment::Rhythm::PPQN

    # Subticks provide finer resolution than ticks for precise timing
    SUBTICKS_PER_TICK = HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_TICK

    # The last item of an ascending list to begin at or before a point, or
    # nil. The block says whether an item begins after the point.
    def self.latest(list, &begins_after)
      index = list.bsearch_index(&begins_after) || list.length
      list[index - 1] if index.positive?
    end

    # The latest item, else the first.
    def self.in_force(list, &begins_after)
      latest(list, &begins_after) || list.first
    end
  end
end

require_relative "time/radix_carry"
require_relative "time/clock_position"
require_relative "time/musical_position"
require_relative "time/smpte_timecode"
require_relative "time/meter_event"
require_relative "time/tempo_event"
require_relative "time/key_signature_event"
require_relative "time/event_map"
require_relative "time/bar_map"
require_relative "time/change_map"
require_relative "time/tempo_map"
require_relative "time/meter_map"
require_relative "time/smpte_converter"
require_relative "time/meter_scale"
require_relative "time/tempo_ramp"
require_relative "time/a_tempo"
require_relative "time/fermata"
require_relative "time/tempo_piece"
require_relative "time/tempo_pieces"
require_relative "time/musical_time_converter"
require_relative "time/conductor"
