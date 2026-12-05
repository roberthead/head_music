module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # Whether an interval is unessential as a HarmonyReader reads the harmony.
  # "In an unessential interval at least one of the notes is foreign to the
  # harmony (nonharmonic). It then resolves to a harmony note or becomes
  # harmonic itself as the other voice moves" (Kennan, p. 30).
  #
  # It falls off the strong beats, where the reader's chord explains nothing
  # away. The chord read in its beat lacks one of its notes, and a note it
  # lacks goes on by step. Where the reader cannot choose between two chords,
  # each of them must lack a note.
  class UnessentialInterval
    def initialize(reader)
      @reader = reader
      @phrases = {}
    end

    def unessential?(interval)
      return false if interval.position.strong?

      foreign = chords_at(interval.position).map { |chord| interval.notes.reject { |note| member?(chord, note) } }
      foreign.none?(&:empty?) && foreign.flatten.any? { |note| left_by_step?(note) }
    end

    private

    def chords_at(position)
      harmony = @reader.at(position)
      [harmony.chord, (harmony.rival if harmony.ambiguous?)].compact
    end

    def member?(chord, note) = chord.pitch_class_numbers.include?(note.pitch.pitch_class.to_i)

    def left_by_step?(note)
      phrases = @phrases[note.voice] ||= HeadMusic::Style::Guideline::Phrases.new(note.voice.notes)
      following = phrases.following(note)
      following && HeadMusic::Analysis::MelodicInterval.new(note, following).step?
    end
  end
end
