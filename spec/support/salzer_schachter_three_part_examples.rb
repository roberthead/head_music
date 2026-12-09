# The examples of "Three-Part Counterpoint, First Species" in Salzer and
# Schachter, Counterpoint in Composition (pp. 26-37), read from the scan. Each
# entry lists its voices from the top down in whole notes, one chord to a bar,
# and `cantus:` names the index of the voice the book labels "cf".
#
# A progression the book prints between double bars is an entry of its own, so
# no motion is read across a double bar. Example 1-84d is the Fux-Mozart
# setting; in bars 8 and 9 the book prints Fux's own bass as small notes, which
# "1-84d Fux" restores.
SALZER_SCHACHTER_THREE_PART_FIRST_SPECIES_EXAMPLES = {
  # Chords, pp. 26-29.
  "1-52" => {voices: ["A|^f|]", "^F|A|]", "D|D|]"]},
  "1-53" => {voices: ["A|f|]", "F|A|]", "D|D|]"]},
  "1-54" => {voices: ["_A|f|]", "F|_A|]", "D|D|]"]},
  "1-55" => {voices: ["^A|^f|]", "^F|^A|]", "D|D|]"]},
  "1-56" => {voices: ["_B|f|]", "F|_B|]", "D|D|]"]},
  "1-57" => {voices: ["B|^f|]", "^F|B|]", "D|D|]"]},
  "1-58" => {voices: ["B|f|]", "F|B|]", "D|D|]"]},
  "1-59" => {voices: ["B|a|]", "A|B|]", "D|D|]"]},
  "1-60" => {voices: ["_B|^f|]", "^F|_B|]", "D|D|]"]},
  "1-61" => {voices: ["B|g|g|_B|]", "G|B|_B|G|]", "D|D|D|D|]"]},
  "1-62" => {voices: ["A|A|_B|=B|B|]", "^F|=F|F|^F|=F|]", "D|D|D|D|D|]"]},
  "1-64" => {voices: ["d|A|]", "A|D|]", "D|D,|]"]},
  "1-65" => {voices: ["F|d|]", "D|F|]", "D,|D,|]"]},
  "1-66" => {voices: ["D|B|]", "B,|D|]", "D,|D,|]"]},
  "1-67a" => {voices: ["G|A-|A|]", "C|E|F|]", "C-|C|D|]"]},
  "1-67b" => {voices: ["G-|G|]", "D|C|]", "B,|C|]"]},
  "1-68a" => {voices: ["c|c|c|]", "G|E|A|]", "C|C|C|]"]},
  "1-68b" => {voices: ["g|e|a|]", "G|E|A|]", "C|C|C|]"]},

  # Incomplete chords, spacing, and the outer voices, pp. 29-31.
  "1-63a" => {cantus: 2, voices: ["e|d-|d|e|]", "G|d|A|G|]", "C|D|F|E|]"]},
  "1-63b" => {key: "F", cantus: 0, voices: ["c|d|f|e|f|]", "G-|G|F|G|F|]", "C|B,|A,|C|F,|]"]},
  "1-70" => {key: "F", cantus: 2, voices: ["e|f|F|G|A|]", "E|D|C|B,|C|]", "G,|F,|A,|G,|F,|]"]},
  "1-72 first" => {cantus: 0, voices: ["c|d|e|f|g|]", "E|G-|G|B-|B|]", "C|B,|C|D|E|]"]},
  "1-72 second" => {
    key: "Gm", cantus: 0,
    voices: ["G|d|c|A|B|c|B|A|G|]", "D-|D|F|C|E|C|D-|D|B,|]", "G,|B,|A,-|A,|G,|A,|G,|^F,|G,|]"]
  },
  "1-73" => {
    key: "Dm", cantus: 2,
    voices: ["d|c-|c|d|e|f|f|g|d|^c|d|]", "A-|A|G|F|E|A-|A|B|A|G|A|]", "D,|F,|E,|D,|G,|F,|A,|G,|F,|E,|D,|]"]
  },

  # Relative motion, p. 32.
  "1-74a" => {voices: ["c|A|]", "E|F|]", "C,|F,|]"]},
  "1-74b" => {voices: ["e|d|]", "B|G|]", "G,|B,|]"]},
  "1-75a" => {voices: ["c|f|]", "E|F|]", "C|A,|]"]},
  "1-75b" => {voices: ["B|e|]", "G|A|]", "E|C|]"]},
  "1-75c" => {voices: ["e|f|]", "C|F|]", "C|A,|]"]},
  "1-75d" => {voices: ["d|e|]", "F|A|]", "D|C|]"]},
  "1-76a" => {voices: ["A|G|F|]", "E|D|C|]", "C|B,|A,|]"]},
  "1-76b" => {voices: ["e|d|c|]", "A|G|F|]", "C|B,|A,|]"]},

  # Cadences, pp. 33-34.
  "1-78a" => {cantus: 2, voices: ["F|E|]", "B,|C|]", "D,|C,|]"]},
  "1-78b" => {cantus: 2, voices: ["B|c|]", "F|E|]", "D,|C,|]"]},
  "1-78c" => {cantus: 2, voices: ["B|c|]", "F|G|]", "D,|C,|]"]},
  "1-79a" => {cantus: 1, voices: ["G-|G|]", "D|C|]", "B,,|C,|]"]},
  "1-79b" => {cantus: 0, voices: ["d|c|]", "G|G|]", "B,|C|]"]},
  "1-79c" => {cantus: 1, voices: ["G|E|]", "D|C|]", "B,,|C,|]"]},
  "1-79d" => {cantus: 0, voices: ["d|c|]", "G|E|]", "B,,|C,|]"]},
  "1-80a" => {cantus: 1, voices: ["B|c|]", "D|C|]", "G,|C,|]"]},
  "1-80b" => {cantus: 1, voices: ["B|c|]", "D|C|]", "G,|C|]"]},
  "1-80c" => {cantus: 0, voices: ["D|C|]", "B,|C|]", "G,|C,|]"]},
  "1-80d" => {cantus: 0, voices: ["d|c|]", "B|c|]", "G,|C|]"]},

  # Complete exercises, pp. 36-37.
  "1-82" => {cantus: 1, voices: ["G-|G|A-|A|B|c|A|G-|G|]", "C|D|E|F|G|E|F|D|C|]", "C|B,|C|A,|G,|A,-|A,|B,|C|]"]},
  "1-83" => {cantus: 1, voices: ["E|G|A-|A|B|c|A|G-|G|]", "C|D|E|F|G|E|F|D|C|]", "C|B,|C|D|G,|A,-|A,|B,|C|]"]},
  "1-84a" => {
    key: "Dm", cantus: 1,
    voices: ["d-|d|c|d|e|f|A|^c|d|]", "D|A|G|F|E|D|F|E|D|]", "D,|F,|E,|D,|G,|F,-|F,|A,|D,|]"]
  },
  "1-84b" => {
    key: "Gm", cantus: 1,
    voices: ["G|B|A|G|e|c|d|^F|G|]", "G,|D|C|B,|A,|G,|B,|A,|G,|]", "G,,-|G,,|A,,|B,,|C,|E,|D,-|D,|G,,|]"]
  },
  "1-84c" => {
    key: "Dm", cantus: 2,
    voices: ["d|c|e|d|e|f|d|^c|d|]", "A-|A|B|A|G|F-|F|G|A|]", "D,|A,|G,|F,|E,|D,|F,|E,|D,|]"]
  },
  "1-84d" => {
    key: "Ddor", cantus: 1,
    voices: ["F|A|c|B|B|d|c|e|d|^c|d|]", "D|F|E|D|G|F|A|G|F|E|D|]", "D,|D,|E,|G,|E,|D,|F,|C|D|A,|D,|]"]
  },
  "1-84d Fux" => {
    key: "Ddor", cantus: 1,
    voices: ["F|A|c|B|B|d|c|e|d|^c|d|]", "D|F|E|D|G|F|A|G|F|E|D|]", "D,|D,|E,|G,|E,|D,|F,|C,|D,|A,|D,|]"]
  }
}.freeze

THREE_PART_VOICE_NAMES = %w[top middle bottom].freeze

# The flow of an example. `order:` lists the voices in another order, by their
# index from the top; `cantus_role: false` leaves the cantus an ordinary voice.
def salzer_schachter_three_part_example(label, order: [0, 1, 2], cantus_role: true)
  params = SALZER_SCHACHTER_THREE_PART_FIRST_SPECIES_EXAMPLES.fetch(label)
  cantus = params[:cantus] if cantus_role
  voices = order.map do |index|
    "V:#{(index == cantus) ? "cantus firmus" : THREE_PART_VOICE_NAMES[index]}\n#{params.fetch(:voices)[index]}"
  end
  HeadMusic::Notation::ABC.parse(
    "X:1\nT:Salzer and Schachter Example #{label}\nM:4/4\nL:1/1\nK:#{params.fetch(:key, "C")}\n#{voices.join("\n")}\n"
  )
end

# The pitches of each chord of an example, from the lowest up.
def salzer_schachter_three_part_chords(label)
  flow = salzer_schachter_three_part_example(label)
  bars = flow.voices.flat_map(&:notes).map { |note| note.position.bar_number }.uniq.sort
  bars.map do |bar|
    downbeat = HeadMusic::Content::Position.new(flow, bar, 1, 0)
    flow.voices.filter_map { |voice| voice.note_at(downbeat)&.pitch }.sort
  end
end
