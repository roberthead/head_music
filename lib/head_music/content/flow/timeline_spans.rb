class HeadMusic::Content::Flow
  # Items that may begin in the middle of a bar -- tempo ramps, "a tempo"
  # points, fermatas, dynamics, or a voice's tuplet groups -- kept in order
  # of their starts. Each runs over the half-open span from its start to its end, and
  # none may overlap another; a point, which ends where it begins, overlaps
  # another at the same position. Adding and finding are binary searches, as
  # a voice may hold thousands of tuplet groups.
  class TimelineSpans
    include Enumerable

    delegate :each, :empty?, :length, to: :@items

    attr_reader :noun

    def initialize(noun)
      @noun = noun
      @items = []
    end

    def add(item)
      index = index_after(item.from)
      neighbors = [(@items[index - 1] if index.positive?), @items[index]].compact
      overlapped = neighbors.find { |other| overlap?(other, item) }
      raise ArgumentError, overlap_message(item, overlapped) if overlapped

      @items.insert(index, item)
      item
    end

    # @return [Object, nil] the removed item that began at a position
    def remove(from)
      index = @items.index { |item| item.from == from }
      @items.delete_at(index) if index
    end

    # @return [Object, nil] the item that has begun by a position and not yet ended
    def covering(position)
      item = latest_at_or_before(position)
      item if item && position < item.to
    end

    # @return [Object, nil] the item that began latest at or before a position
    def latest_at_or_before(position)
      HeadMusic::Time.latest(@items) { |item| item.from > position }
    end

    def to_a
      @items.dup
    end

    def describe(item)
      (item.from == item.to) ? "#{noun} at #{item.from}" : "#{noun} from #{item.from} to #{item.to}"
    end

    private

    def overlap_message(item, overlapped)
      "the #{describe(item)} overlaps the #{describe(overlapped)}"
    end

    def index_after(position)
      @items.bsearch_index { |item| item.from > position } || @items.length
    end

    def overlap?(one, other)
      one.from == other.from || (one.from < other.to && other.from < one.to)
    end
  end
end
