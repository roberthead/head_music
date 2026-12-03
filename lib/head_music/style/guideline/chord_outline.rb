module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # Whether a handful of pitches belongs to one chord of the eighteenth-century
  # vocabulary, complete or not: C, E, and B flat are a dominant seventh chord
  # without its fifth. Sonority names complete chords only, so the pitch
  # classes are tested against each chord in every transposition.
  class ChordOutline
    # The major, minor, and diminished triads are in the vocabulary too, and
    # each lies inside one of these.
    CHORDS = %i[
      major_minor_seventh_chord
      minor_minor_seventh_chord
      half_diminished_seventh_chord
      diminished_seventh_chord
    ].freeze

    def self.chords
      @chords ||= CHORDS.flat_map do |identifier|
        shape = HeadMusic::Analysis::Sonority.get(identifier).pitch_collection.pitch_classes.map(&:to_i)
        (0..11).map { |transposition| shape.map { |number| (number + transposition) % 12 } }
      end
    end

    def initialize(pitches)
      @pitches = pitches
    end

    def chord?
      self.class.chords.any? { |chord| (pitch_class_numbers - chord).empty? }
    end

    private

    def pitch_class_numbers
      @pitch_class_numbers ||= @pitches.map { |pitch| pitch.pitch_class.to_i }.uniq
    end
  end
end
