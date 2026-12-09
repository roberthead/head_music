class HeadMusic::Analysis::Simultaneity
  # Reads the simultaneities of some voices in one pass along each, a cursor
  # to a voice, so the cost grows with the notes and not with their square.
  #
  # Two voices in unison are ordered by the nearest moment at which they sound
  # apart, the earlier of two equally near: the voice below there is below
  # here. The outer voices of a chord then do not depend on the order in
  # which the voices are listed.
  class Walk
    def initialize(voices)
      @lines = voices.map(&:notes)
    end

    def simultaneities
      @simultaneities ||= moments.each_index.map do |index|
        HeadMusic::Analysis::Simultaneity.new(positions[index], ordered(index))
      end
    end

    private

    attr_reader :lines

    def positions
      @positions ||= lines.flatten.map(&:position).sort.uniq(&:to_s)
    end

    # The note of each line sounding at each position, nil where it is silent.
    def moments
      @moments ||= begin
        cursors = Array.new(lines.length, 0)
        positions.map do |position|
          lines.each_with_index.map { |line, voice_index| sounding(line, cursors, voice_index, position) }
        end
      end
    end

    def sounding(line, cursors, voice_index, position)
      cursors[voice_index] += 1 while line[cursors[voice_index]] && line[cursors[voice_index]].next_position <= position
      note = line[cursors[voice_index]]
      note if note && note.position <= position
    end

    def ordered(index)
      sounding = lines.each_index.select { |voice_index| moments[index][voice_index] }
      sounding.sort { |first, second| compare(first, second, index) }.map { |voice_index| moments[index][voice_index] }
    end

    def compare(first, second, index)
      order_at(first, second, index).nonzero? || order_nearby(first, second, index) || first <=> second
    end

    def order_at(first, second, index)
      heights = [first, second].map { |voice_index| moments[index][voice_index]&.pitch&.midi_note_number }
      heights.all? ? heights.first <=> heights.last : 0
    end

    def order_nearby(first, second, index)
      nearby(index).each do |other|
        order = order_at(first, second, other)
        return order unless order.zero?
      end
      nil
    end

    # Every other moment, nearest first, and of two as near the earlier.
    def nearby(index)
      (1...moments.length).lazy.flat_map { |distance| [index - distance, index + distance] }
        .select { |other| other.between?(0, moments.length - 1) }
    end
  end
end
