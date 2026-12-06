# frozen_string_literal: true

module HeadMusic
  module Time
    # An EventMap of values that change only at a barline -- an instrument, a
    # staff system, a clef, a staff assignment -- kept by bar number, each
    # change at its bar's downbeat.
    class BarMap
      def initialize(default: nil)
        @map = EventMap.new(default: default)
      end

      def at(bar_number)
        @map.at(MusicalPosition.new(bar_number))
      end

      # @return [Object] the value now in force from that bar
      def add(bar_number, value)
        @map.add(MusicalPosition.new(bar_number), value).value
      end

      # @return [Hash{Integer => Object}] the authored changes, by bar number
      def changes
        @map.events.to_h { |event| [event.position.bar, event.value] }
      end
    end
  end
end
