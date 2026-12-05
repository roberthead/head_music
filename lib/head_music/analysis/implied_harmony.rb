# A module for musical analysis
module HeadMusic::Analysis; end

# The chord a beat implies, as HarmonyReader reads it: the beat's position,
# the notes sounding in it, the chord, and the rival chord with the margin
# the chord leads it by. An ambiguous beat still holds its leading chord and
# the rival, so both can be shown. A beat is silent when nothing sounds in it.
class HeadMusic::Analysis::ImpliedHarmony < Data.define(:position, :chord, :rival, :margin, :notes, :ambiguous)
  alias_method :ambiguous?, :ambiguous

  def initialize(position:, notes: [], chord: nil, rival: nil, margin: nil, ambiguous: false)
    super(position: position, chord: chord, rival: rival, margin: margin, notes: notes.dup.freeze, ambiguous: ambiguous ? true : false)
  end

  def named? = !chord.nil? && !ambiguous?

  def silent? = notes.empty?

  def chord_tones
    return [] unless chord

    numbers = chord.pitch_class_numbers
    notes.select { |note| numbers.include?(note.pitch.pitch_class.to_i) }
  end

  # A note of this beat, and no other that looks like one.
  def chord_tone?(note) = chord_tones.any? { |tone| tone.equal?(note) }

  def to_s
    return "silent" if silent?
    return "unnamed" unless chord
    return chord.to_s unless ambiguous?

    "ambiguous: #{[chord, rival].compact.map(&:numeral).join(" or ")} in #{chord.key.name}"
  end

  def inspect = "#<#{self.class.name} #{position} #{self}>"
end
