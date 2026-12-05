# The two-voice examples under which Kent Kennan prints Roman numerals, in
# Counterpoint: Based on Eighteenth-Century Practice, 3rd ed., each rebuilt
# in ABC from its page.
#
# numerals: holds, for each bar, one entry for each beat:
#
#   "V6"        the numeral he prints under the beat, compared whole
#   "~V7"       a numeral whose figure does not show the bass that sounds on
#               the beat: he prints no inversions under the example, or the
#               numeral stands inside the beat. Compared by root, quality,
#               and triad or seventh chord
#   [.., ..]    either reading: his own parenthesis, as in "V64 (vii°6)", or
#               a seventh that his line adds inside the beat, as in "V —— 7"
#   "B major: ~IV"  a numeral he reads in another key than the one in force
#   nil         he prints nothing new, and the chord in force is compared by
#               its root alone
#   NONE        he prints nothing, and no chord of his is in force
#
# The beat's numeral is the one in force at its start. A chord he changes to
# inside a beat is left out, as (vii°6) and I6 are after IV in Ch. 3 Ex. 16a.
# His stacked figures are written as the reader writes them (V65, V42), his
# "°7/ii" as "vii°7/ii", and the case of the degree an applied chord leans on
# is not compared: he prints V6/iii before III (p. 58).
#
# keys: holds where he changes key, by [bar, beat].
#
# circled: holds the notes he circles as nonharmonic, by voice, bar, and
# beat. Every other note of the beat is a chord tone to him. unjudged: holds
# the notes that sound under a chord he changes to inside the beat.
#
# differences: names each beat the reader reads otherwise, with the reader's
# answer and the reason with his page:
#
#   differences: {[1, 3] => ["ambiguous: IV or ii6 in C major", "p. 30: ..."]}
#
# tone_differences: does the same for a note of a circled example:
#
#   tone_differences: {[:upper, 1, 3, "A4"] => "p. 30: ..."}
module KennanExamples
  NONE = :unlabelled
  FIGURED = %r{\A(?<degree>[IViv]+)(?<mark>[°ø]?)(?<figure>\d*)(?:/(?<target>.+))?\z}
  SEVENTH_FIGURES = %w[7 65 43 42].freeze

  Example = Data.define(
    :page, :label, :source, :key, :meter, :unit, :upper, :lower,
    :numerals, :keys, :circled, :unjudged, :differences, :tone_differences
  ) do
    def initialize(numerals: {}, keys: {}, circled: nil, unjudged: {}, differences: {}, tone_differences: {}, **rest)
      super
    end

    def title = "#{label}, p. #{page}: #{source}"

    def home = HeadMusic::Rudiment::Key.get(key)

    def circles? = !circled.nil?

    def flow
      HeadMusic::Notation::ABC.parse(<<~ABC)
        X:1
        M:#{meter}
        L:#{unit}
        K:#{key.sub(" major", "").sub(" minor", "m")}
        V:upper
        #{upper} |]
        V:lower
        #{lower} |]
      ABC
    end
  end

  # One reading he prints for a beat. A carried label is compared by its root.
  Label = Data.define(:key, :numeral, :match) do
    def self.parse(text, key)
      parts = text.match(/\A(?:(?<key>.+): )?(?<loose>~)?(?<numeral>.+)\z/)
      new(key: parts[:key] || key, numeral: parts[:numeral], match: parts[:loose] ? :chord : :exact)
    end

    def carried = with(match: :root)

    def matches?(chord)
      chord.key == HeadMusic::Rudiment::Key.get(key) && form(chord.numeral) == form(numeral)
    end

    def to_s
      text = {exact: numeral, chord: "~#{numeral}", root: "(#{numeral})"}.fetch(match)
      "#{text} in #{key}"
    end

    private

    def form(text)
      parts = FIGURED.match(text)
      return text unless parts

      mark = (match == :root) ? parts[:mark].tr("ø", "°") : parts[:mark]
      "#{parts[:degree]}#{mark}#{figure_of(parts[:figure])}#{"/#{parts[:target].upcase}" if parts[:target]}"
    end

    def figure_of(figure)
      case match
      when :exact then figure
      when :chord then SEVENTH_FIGURES.include?(figure) ? "7" : ""
      else ""
      end
    end
  end

  # A beat of an example: what Kennan prints, what the reader reads, and the
  # difference recorded for it, if any.
  Row = Data.define(:bar, :beat, :labels, :harmony, :difference) do
    def labelled? = labels.any?

    def agrees? = harmony.named? && labels.any? { |label| label.matches?(harmony.chord) }

    def status
      return difference ? :stale : :unlabelled unless labelled?
      return difference ? :stale : :agrees if agrees?
      return :differs unless difference

      (difference.first == harmony.to_s) ? :named : :stale
    end

    def to_s
      printed = labelled? ? labels.join(" or ") : "nothing"
      recorded = " (recorded: #{difference.first})" if difference
      "bar #{bar} beat #{beat}: Kennan #{printed}; reader #{harmony}#{recorded}"
    end
  end

  # A note sounding in a beat of an example that circles its nonharmonic
  # tones: Kennan's verdict, the reader's, and the difference recorded.
  Tone = Data.define(:voice, :bar, :beat, :note, :circled, :judged, :chord_tone, :difference) do
    def pitch = note.pitch.to_s.tr("♯♭", "#b")

    def agrees? = circled != chord_tone

    def status
      return difference ? :stale : :unjudged unless judged
      return difference ? :stale : :agrees if agrees?

      difference ? :named : :differs
    end

    def to_s
      "bar #{bar} beat #{beat}, #{voice} #{pitch}: Kennan #{circled ? "nonharmonic" : "chord tone"}; " \
        "reader #{chord_tone ? "chord tone" : "no chord tone"}"
    end
  end

  # The reader's answers for an example, beat by beat, beside Kennan's.
  class Reading
    attr_reader :example

    def initialize(example)
      @example = example
    end

    def flow
      @flow ||= example.flow
    end

    def reader
      @reader ||= HeadMusic::Analysis::HarmonyReader.new(flow, home: example.home)
    end

    def rows
      @rows ||= begin
        in_force = []
        reader.harmonies.map do |harmony|
          bar, beat = place(harmony)
          labels, in_force = labels_at(bar, beat, in_force)
          Row.new(bar: bar, beat: beat, labels: labels, harmony: harmony, difference: example.differences[[bar, beat]])
        end
      end
    end

    def tones
      @tones ||= reader.harmonies.flat_map do |harmony|
        harmony.notes.map { |note| tone(harmony, note) }
      end
    end

    def unnamed_chords = rows.select { |row| row.status == :differs }.map(&:to_s)

    def unnamed_tones = tones.select { |tone| tone.status == :differs }.map(&:to_s)

    def stale_differences
      found = (rows + tones).select { |entry| entry.status == :stale }.map(&:to_s)
      found + (unplaced(example.differences, rows) + unplaced(example.tone_differences, tones)).map { |key| "no such place: #{key.inspect}" }
    end

    def voice_lengths
      flow.voices.map { |voice| voice.voice_events.sum { |event| event.rhythmic_duration.fraction } }
    end

    private

    def place(harmony)
      position = harmony.position
      meter = flow.meter_at(position.bar_number)
      [position.bar_number, (position.count - 1) / (meter.counts_per_bar / meter.beats_per_bar) + 1]
    end

    def labels_at(bar, beat, in_force)
      entry = example.numerals.fetch(bar, [])[beat - 1]
      return [[], []] if entry == NONE
      return [in_force.map(&:carried), in_force] if entry.nil?

      labels = Array(entry).map { |text| Label.parse(text, key_at(bar, beat)) }
      [labels, labels]
    end

    def key_at(bar, beat)
      changes = example.keys.select { |place, _| (place <=> [bar, beat]) <= 0 }
      changes.empty? ? example.key : changes.max_by(&:first).last
    end

    def tone(harmony, note)
      bar, beat = place(harmony)
      voice = note.voice.equal?(flow.voices.first) ? :upper : :lower
      Tone.new(
        voice: voice, bar: bar, beat: beat, note: note,
        circled: listed?(example.circled, voice, bar, beat, note),
        judged: example.circles? && !listed?(example.unjudged, voice, bar, beat, note),
        chord_tone: harmony.named? && harmony.chord_tone?(note),
        difference: example.tone_differences[[voice, bar, beat, note.pitch.to_s.tr("♯♭", "#b")]]
      )
    end

    def listed?(table, voice, bar, beat, note)
      names = table&.dig(voice, bar, beat - 1) || []
      names.any? { |name| HeadMusic::Rudiment::Pitch.get(name) == note.pitch }
    end

    def unplaced(differences, entries)
      differences.keys.reject { |key| entries.any? { |entry| key_of(entry) == key } }
    end

    def key_of(entry)
      entry.is_a?(Tone) ? [entry.voice, entry.bar, entry.beat, entry.pitch] : [entry.bar, entry.beat]
    end
  end

  CADENCE_BAR_ONE = "e d c B A2 f d".freeze
  CADENCE_BASS_ONE = "C,2 E,2 F, E, D,2".freeze
  CADENCE_NUMERALS_ONE = %w[I I6 IV ii].freeze

  ALL = [
    Example.new(
      page: 21, label: "Ch. 3 Ex. 6", source: "Bach, Invention No. 11, bars 1-2",
      key: "G minor", meter: "4/4", unit: "1/16",
      upper: "z D =E ^F G A B G A G F E D c B A | G F =E D C B A G d c B d c B A c | B",
      lower: "G,,4 z2 G,2 ^F, G, A, G, ^F,2 =F,2 | =E, F, G, F, E,2 _E,2 D,2 G,2- G,2 ^F,2 | G,",
      numerals: {1 => ["i", nil, "V6", %w[V65 V6]], 2 => ["IV6", %w[IV65 IV6], "i64", "V7"], 3 => ["i"]},
      circled: {
        upper: {1 => [%w[E4 F#4], %w[A4], %w[G4 E4], %w[Bb4]], 2 => [%w[F4 D4], %w[A4], %w[C5], %w[Bb4]]},
        lower: {1 => [[], [], %w[G3], []], 2 => [%w[F3], [], [], %w[G3]]}
      },
      unjudged: {
        upper: {1 => [[], [], [], %w[Bb4 A4]], 2 => [[], %w[A4 G4], [], []]},
        lower: {1 => [[], [], [], %w[F3]], 2 => [[], %w[Eb3], [], []]}
      },
      differences: {
        [2, 1] => ["ambiguous: vii°/VII or IV6 in G minor", "p. 21: too close to call: E natural, the raised sixth degree, is heard first as the leading tone of F; his IV6 is the rival"],
        [2, 2] => ["vii°/VII in G minor", "p. 21: gap in the reader: E natural, G, and B flat are named the leading tone chord of F, where he hears IV on the raised sixth degree with passing notes"],
        [2, 4] => ["i in G minor", "p. 21: gap in the reader: the bass G tied into the beat, which he circles, is taken for a root, and the V7 above it is lost"]
      },
      tone_differences: {
        [:upper, 2, 1, "G4"] => "p. 21: follows from the chord: the beat is not named, so no note of it is a chord tone",
        [:upper, 2, 1, "E4"] => "p. 21: follows from the chord: the beat is not named, so no note of it is a chord tone",
        [:lower, 2, 1, "E3"] => "p. 21: follows from the chord: the beat is not named, so no note of it is a chord tone",
        [:lower, 2, 1, "G3"] => "p. 21: follows from the chord: the beat is not named, so no note of it is a chord tone",
        [:upper, 2, 2, "C4"] => "p. 21: follows from the chord: C is the fifth of his IV, and no note of the reader's leading tone chord of F",
        [:upper, 2, 4, "C5"] => "p. 21: follows from the chord: the reader reads i where he reads V7",
        [:upper, 2, 4, "Bb4"] => "p. 21: follows from the chord: the reader reads i where he reads V7",
        [:upper, 2, 4, "A4"] => "p. 21: follows from the chord: the reader reads i where he reads V7",
        [:lower, 2, 4, "G3"] => "p. 21: follows from the chord: the reader reads i where he reads V7",
        [:lower, 2, 4, "F#3"] => "p. 21: follows from the chord: the reader reads i where he reads V7"
      }
    ),
    Example.new(
      page: 24, label: "Ch. 3 Ex. 11a", source: "Kennan, a weak succession",
      key: "C major", meter: "4/4", unit: "1/4",
      upper: "G B c A", lower: "B, G, F, F",
      numerals: {1 => [nil, "V", "IV", NONE]}
    ),
    Example.new(
      page: 24, label: "Ch. 3 Ex. 11b", source: "Kennan, a weak succession",
      key: "C major", meter: "4/4", unit: "1/4",
      upper: "F/ A/ d/ f/ e2", lower: "D,2 C,2",
      numerals: {1 => ["ii", nil, "I", nil]}
    ),
    Example.new(
      page: 24, label: "Ch. 3 Ex. 11c", source: "Kennan, vi6 approached by leap",
      key: "C major", meter: "4/4", unit: "1/4",
      upper: "c G A B", lower: "C, E, C, G,",
      numerals: {1 => [nil, nil, "vi6", NONE]}
    ),
    Example.new(
      page: 24, label: "Ch. 3 Ex. 12a", source: "Kennan, the cadential six-four",
      key: "C major", meter: "3/4", unit: "1/4",
      upper: "G/ c/ E D/ C/ | C3", lower: "E,/ F,/ G, G,, | C,3",
      numerals: {1 => %w[I6 I64 V], 2 => ["I", nil, nil]}
    ),
    Example.new(
      page: 24, label: "Ch. 3 Ex. 12b", source: "Kennan, the cadential six-four",
      key: "C major", meter: "4/4", unit: "1/4",
      upper: "z3 f | e d/ c/ B3/2 c/ | c3", lower: "z3 D, | G,2 G,,2 | C,3",
      numerals: {1 => [nil, nil, nil, "ii"], 2 => ["I64", nil, "V", nil], 3 => ["I", nil, nil]},
      differences: {
        [2, 1] => ["ambiguous: iii6 or I64 in C major", "p. 24: six-four reading: E over G with no C; the cadential six-four he names is the rival"],
        [2, 2] => ["V in C major", "p. 24: six-four reading: he holds the six-four through D and C; the reader already hears the V it decorates (p. 27)"]
      }
    ),
    Example.new(
      page: 25, label: "Ch. 3 Ex. 12c", source: "Kennan, the passing six-four",
      key: "C major", meter: "3/4", unit: "1/4",
      upper: "F/ C/ E/ C/ A/ C/ | G", lower: "A, G, F, | E,",
      numerals: {1 => %w[IV6 I64 IV], 2 => ["I6"]},
      differences: {
        [2, 1] => ["iii in C major", "p. 25: gap in the reader: G over E with no C in the beat; the reader does not carry the root \"heard just previously\" (p. 22) and takes the bass for one"]
      }
    ),
    Example.new(
      page: 25, label: "Ch. 3 Ex. 12d", source: "Kennan, the passing six-four",
      key: "C major", meter: "3/4", unit: "1/4",
      upper: "c B c", lower: "C, D, E,",
      numerals: {1 => [nil, %w[V64 vii°6], NONE]}
    ),
    Example.new(
      page: 25, label: "Ch. 3 Ex. 12e", source: "Kennan, the six-four in chord repetition",
      key: "C major", meter: "3/4", unit: "1/4",
      upper: "c/ B/ c/ G/ e/ c/", lower: "E C G,",
      numerals: {1 => %w[I6 I I64]}
    ),
    Example.new(
      page: 25, label: "Ch. 3 Ex. 12f", source: "Kennan, the embellishing six-four",
      key: "C major", meter: "3/4", unit: "1/4",
      upper: "E/ G/ A/ F/ G/ E/", lower: "C,3",
      numerals: {1 => %w[I IV64 I]},
      differences: {
        [1, 2] => ["ambiguous: I or IV64 in C major", "p. 25: six-four reading: A and F over the held C, a double neighbor \"on purely linear grounds\"; his IV64 is the rival"]
      }
    ),
    Example.new(
      page: 26, label: "Ch. 3 Ex. 13a", source: "Kennan, a poor six-four",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "c/ g/ a/ f/", lower: "E C",
      numerals: {1 => %w[I6 IV64]}
    ),
    Example.new(
      page: 26, label: "Ch. 3 Ex. 13b", source: "Kennan, a poor six-four",
      key: "C major", meter: "4/4", unit: "1/4",
      upper: "c B A G", lower: "C D F G",
      numerals: {1 => %w[I V64 IV V]},
      differences: {
        [1, 2] => ["vii°6 in C major", "p. 26: dominant twin: B over D with no G; he names V64, the reader the leading tone triad inside it, which he prints beside it in Ex. 12d"]
      }
    ),
    Example.new(
      page: 28, label: "Ch. 3 Ex. 16a", source: "Bach, Invention No. 1, the final cadence",
      key: "C major", meter: "4/4", unit: "1/16",
      upper: "z8 A B c E D c F B | c16", lower: "z8 F, D, E, F, G,2 G,,2 | C,,16",
      numerals: {1 => [nil, nil, "IV", %w[V V7]], 2 => ["I", nil, nil, nil]}
    ),
    Example.new(
      page: 28, label: "Ch. 3 Ex. 16b", source: "Bach, Invention No. 2, the final cadence",
      key: "C minor", meter: "4/4", unit: "1/16",
      upper: "z8 g3 a d3 c | c16", lower: "z8 C, G,, A,, F,, G,,2 G,,2 | C,,16",
      numerals: {1 => [nil, nil, "i", "V"], 2 => ["i", nil, nil, nil]}
    ),
    Example.new(
      page: 28, label: "Ch. 3 Ex. 16c", source: "Bach, Invention No. 3, the final cadence",
      key: "D major", meter: "3/8", unit: "1/16",
      upper: "D G E3 D | D6", lower: "F,, G,, A,,4 | D,,6",
      numerals: {1 => ["I6", "V", nil], 2 => ["I", nil, nil]}
    ),
    Example.new(
      page: 28, label: "Ch. 3 Ex. 16d", source: "Bach, Invention No. 7, the final cadence",
      key: "E minor", meter: "4/4", unit: "1/16",
      upper: "A3 G F3 E E8", lower: "^D,2 E,2 B,2 B,,2 E,8",
      numerals: {1 => ["V6", "V", "i", nil]},
      differences: {
        [1, 1] => ["V65 in E minor", "p. 28: figure: he figures the triad; the reader counts the A over D sharp as its seventh"]
      }
    ),
    Example.new(
      page: 28, label: "Ch. 3 Ex. 16e", source: "Bach, Invention No. 5, the final cadence",
      key: "Eb major", meter: "4/4", unit: "1/16",
      upper: "g3 (3f/e/f/ f4 e8", lower: "E,2 G,,2 A,,2 B,,2 E,,8",
      numerals: {1 => ["I", "ii6", "I", nil]},
      differences: {
        [1, 2] => ["ambiguous: V42 or ii6 in E♭ major", "p. 28: chord changes inside the beat: ii6 over A flat, then V over B flat; his ii6 is the rival"]
      }
    ),
    Example.new(
      page: 28, label: "Ch. 3 Ex. 16f", source: "Bach, Invention No. 4, the final cadence",
      key: "D minor", meter: "3/8", unit: "1/16",
      upper: "d =B ^c3 d | d =c B A G F | B ^C D E F G | A d F2 E D | D6",
      lower: "F, G, A,2 A,,2 | B,,3 C, B,, A,, | G,, B, A, G, F, E, | F, G, A,2 A,,2 | D,,6",
      numerals: {1 => ["i6", "V", nil], 2 => ["VI", nil, "iv6"], 3 => ["vii°43", nil, nil], 4 => %w[i6 i64 V], 5 => ["i", nil, nil]},
      differences: {
        [1, 1] => ["ambiguous: V42/VII or i6 in D minor", "p. 28: chord changes inside the beat: i6, then (IV) on the second sixteenth; D, B natural, F, and G together spell the reader's leader, and his i6 is the rival"],
        [2, 3] => ["ambiguous: iv6 or VI in D minor", "p. 28: too close to call: his iv6 leads; the VI held from the downbeat is the rival"],
        [3, 1] => ["iv in D minor", "p. 28: one chord held through other notes: he reads vii°43 through the bar; the reader names the downbeat's G and B flat"],
        [3, 2] => ["i64 in D minor", "p. 28: one chord held through other notes: he reads vii°43 through the bar; the reader names D over A"],
        [3, 3] => ["i6 in D minor", "p. 28: one chord held through other notes: he reads vii°43 through the bar; the reader names F over F"],
        [4, 2] => ["ambiguous: i64 or III6 in D minor", "p. 28: six-four reading: F over A with no D; his cadential i64 leads, and III6 is the rival"]
      }
    ),
    Example.new(
      page: 30, label: "Ch. 3 Ex. 19", source: "Kennan, essential and unessential intervals",
      key: "C major", meter: "4/4", unit: "1/8",
      upper: "#{CADENCE_BAR_ONE} | c B A B c4", lower: "#{CADENCE_BASS_ONE} | G,3 F, E, D, C,2",
      numerals: {1 => CADENCE_NUMERALS_ONE, 2 => ["V", %w[V V7], "I6", "I"]},
      circled: {
        upper: {1 => [%w[D5], %w[B4], [], []], 2 => [%w[C5], %w[A4], [], []]},
        lower: {1 => [[], [], %w[E3], []], 2 => [[], [], %w[D3], []]}
      },
      differences: {
        [1, 3] => ["ambiguous: IV or ii6 in C major", "p. 30: too close to call: his IV leads; ii6 is the rival, since ii follows and the path pays to change root on the last beat"]
      },
      tone_differences: {
        [:upper, 1, 3, "A4"] => "p. 30: follows from the chord: the beat is not named, so no note of it is a chord tone",
        [:lower, 1, 3, "F3"] => "p. 30: follows from the chord: the beat is not named, so no note of it is a chord tone"
      }
    ),
    Example.new(
      page: 31, label: "Ch. 3 Ex. 21", source: "C. P. E. Bach, Kurze und leichte Klavierstücke, No. 1",
      key: "G major", meter: "2/4", unit: "1/16",
      upper: "B2 d2 c2 B2 | A2 c4 B A | c B A G B A G F | G4 z4",
      lower: "G,,4 G,4 | F,2 A,2 D,2 F,2 | G,2 B,,2 C,2 D,2 | G,2 D,2 G,,2 z2",
      numerals: {1 => ["I", nil], 2 => ["~V7", nil], 3 => ["I", "~ii"], 4 => ["I", nil]},
      differences: {
        [2, 1] => ["vii° in G major", "p. 31: dominant twin: F sharp, A, and C with no D in the beat; he names the V7 whose root comes on the next beat"],
        [3, 2] => ["ambiguous: I64 or V42 in G major", "p. 31: chord changes inside the beat: ii under C, then V under D"]
      }
    ),
    Example.new(
      page: 32, label: "Ch. 3 Ex. 22a", source: "Bach, Invention No. 14, bar 7",
      key: "Bb major", meter: "4/4", unit: "1/32",
      upper: "z4 F4 B4 d4", lower: "D,2 B,, C, D, C, B,,2 F,2 D,2 B,2 F,2",
      numerals: {1 => ["~I", nil]}
    ),
    Example.new(
      page: 32, label: "Ch. 3 Ex. 22b", source: "Bach, Invention No. 4, bar 3",
      key: "D minor", meter: "3/8", unit: "1/16",
      upper: "F2 A2 d2", lower: "D, E, F, G, A, B,",
      numerals: {1 => ["~i", nil, nil]}
    ),
    Example.new(
      page: 35, label: "Ch. 4 Ex. 2", source: "Kennan, a 1:1 exercise",
      key: "Ab major", meter: "4/2", unit: "1/2",
      upper: "A G A B | c d B G | A4", lower: "A, B, C G, | A, F, D, E, | A,,4",
      numerals: {1 => ["I", %w[V64 vii°6], "I6", "V6"], 2 => %w[I IV6 ii6 V], 3 => ["I", nil, nil, nil]},
      differences: {
        [1, 4] => ["vii° in A♭ major", "p. 35: dominant twin: B flat over G with no E flat; he names V6, the reader the leading tone triad inside it"],
        [2, 3] => ["ambiguous: ii6 or V42 in A♭ major", "p. 35: too close to call: his ii6 leads; V42 is the rival, since V follows"]
      }
    ),
    Example.new(
      page: 43, label: "Ch. 4 Ex. 10", source: "Kennan, harmonic and nonharmonic tones in 2:1",
      key: "C major", meter: "4/4", unit: "1/8",
      upper: "#{CADENCE_BAR_ONE} | c B A B c4", lower: "#{CADENCE_BASS_ONE} | G,2 G,,2 C,4",
      numerals: {1 => CADENCE_NUMERALS_ONE, 2 => ["V", nil, "I", nil]},
      circled: {
        upper: {1 => [%w[D5], %w[B4], [], []], 2 => [%w[C5], %w[A4], [], []]},
        lower: {1 => [[], [], %w[E3], []]}
      },
      differences: {
        [1, 3] => ["ambiguous: IV or ii6 in C major", "p. 43: too close to call: his IV leads; ii6 is the rival, since ii follows and the path pays to change root on the last beat"]
      },
      tone_differences: {
        [:upper, 1, 3, "A4"] => "p. 43: follows from the chord: the beat is not named, so no note of it is a chord tone",
        [:lower, 1, 3, "F3"] => "p. 43: follows from the chord: the beat is not named, so no note of it is a chord tone"
      }
    ),
    Example.new(
      page: 44, label: "Ch. 4 Ex. 12", source: "Kennan, a nonharmonic quarter note",
      key: "C major", meter: "4/4", unit: "1/8",
      upper: "#{CADENCE_BAR_ONE} | c2 B2 c4", lower: "#{CADENCE_BASS_ONE} | G, ^F, G, G,, C,4",
      numerals: {1 => CADENCE_NUMERALS_ONE, 2 => ["V", nil, "I", nil]},
      circled: {
        upper: {1 => [%w[D5], %w[B4], [], []], 2 => [%w[C5], [], [], []]},
        lower: {1 => [[], [], %w[E3], []], 2 => [%w[F#3], [], [], []]}
      },
      differences: {
        [1, 3] => ["ambiguous: IV or ii6 in C major", "p. 44: too close to call: his IV leads; ii6 is the rival, since ii follows and the path pays to change root on the last beat"],
        [2, 1] => ["I64 in C major", "p. 44: six-four reading: he circles the C over G as foreign to V; the reader names the cadential six-four"]
      },
      tone_differences: {
        [:upper, 1, 3, "A4"] => "p. 44: follows from the chord: the beat is not named, so no note of it is a chord tone",
        [:lower, 1, 3, "F3"] => "p. 44: follows from the chord: the beat is not named, so no note of it is a chord tone",
        [:upper, 2, 1, "C5"] => "p. 44: follows from the chord: C is the root of the reader's I64"
      }
    ),
    Example.new(
      page: 44, label: "Ch. 4 Ex. 13a", source: "Kennan, an essential second",
      key: "C major", meter: "3/4", unit: "1/8",
      upper: "B d G B c2", lower: "G,2 F,2 E,2",
      numerals: {1 => %w[V V42 I6]}
    ),
    Example.new(
      page: 44, label: "Ch. 4 Ex. 13b", source: "Kennan, an essential seventh",
      key: "C major", meter: "3/4", unit: "1/8",
      upper: "c A d c B2", lower: "D,2 F,2 G,2",
      numerals: {1 => %w[ii7 ii65 V]}
    ),
    Example.new(
      page: 50, label: "Ch. 5 Ex. 2", source: "Bach, The Well-Tempered Clavier I, Fugue 12, bars 1-7",
      key: "F minor", meter: "4/4", unit: "1/16",
      upper: "z16 | z16 | z16 | z4 F4 A4 G4 | ^F4 =B4 c4 =F4 | =E4 _E4 =D8 | C2",
      lower: "z4 C4 D4 C4 | =B,4 =E4 F4 _B,4 | =A,4 _A,4 G,8 | F,2 F, G, A,2 A, B, C =B,, C, =D, E,4 | " \
        "z C, =D, E, F,4 z E, F, G, A,4 | z G, =A, =B, C4- C2 B, A, B,4 | C2",
      keys: {[4, 1] => "C minor"},
      numerals: {4 => [["F minor: ~i", "~iv"], nil, nil, "~i"], 5 => ["~vii°7/v", "~V7", "~i", "~iv"], 6 => ["~I", "~i", "~V", nil], 7 => ["~i"]},
      differences: {
        [4, 3] => ["ambiguous: i64 or III6 in F minor", "p. 50: too close to call: A flat over C as the bass moves on; his pivot chord leads, as a six-four"],
        [4, 4] => ["VII in F minor", "p. 50: key reading: G over E flat is his i in C minor; the reader stays in F minor and takes the bass for the root of VII"],
        [5, 1] => ["ambiguous: v or III6 in F minor", "p. 50: key reading: F sharp over C, D, and E flat is the leading tone of v in his C minor; F minor, where the reader stays, has no chord that holds it as spelled"],
        [5, 2] => ["V42/V in F minor", "p. 50: key reading: the same chord, his V7 in C minor; the reader stays in F minor"],
        [5, 3] => ["i in F minor", "p. 50: key reading: C over E flat, F, and G is his i in C minor; the reader stays in F minor and hears the fifth of its tonic"],
        [5, 4] => ["i6 in F minor", "p. 50: key reading: the same chord, his iv in C minor; the reader stays in F minor"],
        [6, 1] => ["V64 in F minor", "p. 50: key reading: the same chord, his I in C minor; the reader stays in F minor"],
        [6, 2] => ["v in F minor", "p. 50: key reading: the same chord, his i in C minor; the reader stays in F minor"],
        [6, 3] => ["viiø42/VII in F minor", "p. 50: key reading: D over C, B, and A is his V in C minor; the reader stays in F minor"],
        [6, 4] => ["vii°/V in F minor", "p. 50: key reading: D over B is his V in C minor; the reader stays in F minor and names the leading tone triad inside it"],
        [7, 1] => ["V in F minor", "p. 50: key reading: the same root, his i in C minor; the reader stays in F minor"]
      }
    ),
    Example.new(
      page: 51, label: "Ch. 5 Ex. 4", source: "Bach, French Suite No. 6, Allemande, bars 25-26",
      key: "E major", meter: "4/4", unit: "1/16",
      upper: "E F G A B E =d E c B A c e A c G | F G ^A B c F e F d c B d f d =a f",
      lower: "E,,2 B,2 G,2 E,2 A,2 A,,2 C,2 E,2 | ^A,,2 C2 ^A,2 F,2 B,2 B,,2 D,2 F,2",
      numerals: {1 => [nil, "~V7/IV", "IV", nil], 2 => ["V65/V", nil, "V", nil]},
      differences: {
        [1, 2] => ["I6 in E major", "p. 51: gap in the reader: D natural, the seventh of his V7/IV, sounds for one sixteenth and weighs too little against the tonic triad around it"],
        [2, 1] => ["V6/V in E major", "p. 51: figure: he figures the half bar; its seventh, E, first sounds in the next beat"],
        [2, 4] => ["vii° in E major", "p. 51: dominant twin: D sharp, F sharp, and A with no B in the beat; he holds V"]
      }
    ),
    Example.new(
      page: 52, label: "Ch. 5 Ex. 5", source: "Bach, Invention No. 6, bars 33-42",
      key: "G# minor", meter: "3/8", unit: "1/32",
      upper: "d2 =a4 g4 f2- | f2 e d e2 c ^B c2 e d | e2 g4 f4 e2- | e2 d c d2 B A B2 c B | c2 e4 d4 c2- | " \
        "c2 B A B2 G ^^F G2 =A G | =A2 c B c2 A G A2 e d | e2 ^^F ^E F2 A G A2 B, A, | " \
        "B,2 G2 E2 C2 A,2 ^^F2 | G2 D2 B,2 G,2",
      lower: "^B,4 C4 D4 | G,4 C4 B,4 | A,4 B,4 C4 | F,4 B,4 D4 | ^^F,4 G,4 A,4 | D,4 G,4 B,4 | " \
        "C,4 z4 C4- | C4 A,4 ^^F,4 | G,4 C,4 D,4 | G,,4 z2 G,,2",
      numerals: {
        1 => ["~vii°7/iv", nil, nil], 2 => ["~iv", nil, nil], 3 => ["~viiø7/III", nil, nil], 4 => ["~III", nil, nil],
        5 => ["~vii°7", nil, nil], 6 => ["~i", nil, nil], 7 => ["~N", nil, nil], 8 => [nil, "~V", nil],
        9 => %w[~i ~iv ~V], 10 => ["~i", nil]
      },
      differences: {
        [1, 2] => ["ambiguous: iv or IV in G♯ minor", "p. 52: one chord held through other notes: he reads vii°7/iv through the bar; A natural, foreign to the key and to iv, stops the reader naming the beat"],
        [1, 3] => ["i43 in G♯ minor", "p. 52: one chord held through other notes: he reads vii°7/iv through the bar; the reader names G sharp and F sharp over D sharp"],
        [2, 1] => ["i7 in G♯ minor", "p. 52: gap in the reader: F sharp tied over the bar is a suspension to him; the reader counts it and reads i7 over G sharp, the fifth of his iv"],
        [3, 1] => ["iiø7 in G♯ minor", "p. 52: another numeral for the same chord: the key's own iiø7, which he names by the III it leads to"],
        [3, 2] => ["i65 in G♯ minor", "p. 52: one chord held through other notes: he reads viiø7/III through the bar; the reader names G sharp and F sharp over B"],
        [3, 3] => ["iv in G♯ minor", "p. 52: one chord held through other notes: he reads viiø7/III through the bar; the reader names E over C sharp"],
        [4, 1] => ["ambiguous: VII or III64 in G♯ minor", "p. 52: gap in the reader: E tied over the bar is a suspension to him; over the bass F sharp the reader leans to VII, and his III is the rival"],
        [5, 2] => ["ambiguous: VI6 or i in G♯ minor", "p. 52: one chord held through other notes: he reads vii°7 through the bar; E over G sharp is too close to call"],
        [5, 3] => ["V43 in G♯ minor", "p. 52: dominant twin: he holds vii°7; D sharp and C sharp over A sharp are named the V7 it lies inside"],
        [6, 1] => ["V7 in G♯ minor", "p. 52: one chord held through other notes: he reads i through the bar; C sharp tied over the bar, A sharp, and the bass D sharp spell V7 to the reader"],
        [7, 1] => ["ambiguous: iv or IV in G♯ minor", "p. 52: outside the vocabulary: the Neapolitan; A natural, foreign to the key and to iv, stops the reader naming the beat"],
        [7, 2] => ["iv in G♯ minor", "p. 52: outside the vocabulary: the Neapolitan, named iv, with which it shares C sharp; its A natural is slight in the beat"],
        [7, 3] => ["ambiguous: iv or IV in G♯ minor", "p. 52: outside the vocabulary: the Neapolitan; A natural, foreign to the key and to iv, stops the reader naming the beat"],
        [8, 1] => ["iv in G♯ minor", "p. 52: outside the vocabulary: the Neapolitan, named iv, with which it shares C sharp and E; no A natural sounds in the beat"],
        [8, 2] => ["vii°6 in G♯ minor", "p. 52: dominant twin: the leading tone chord with no D sharp in the beat; he names V"],
        [8, 3] => ["vii° in G♯ minor", "p. 52: dominant twin: the leading tone chord with no D sharp in the beat; he holds V"]
      }
    ),
    Example.new(
      page: 53, label: "Ch. 5 Ex. 6", source: "Bach, French Suite No. 6, Polonaise, bars 5-8",
      key: "E major", meter: "3/4", unit: "1/16",
      upper: "g a b2 a4 g4 | ^A2 c2 f8 | F2 G ^A B2 c d e2 d c | f e d c B8",
      lower: "E2 D2 C2 E2 B,2 E2 | C2 E2 B,2 E2 ^A,2 E2 | B,2 D2 D,2 B,2 F,2 ^A,2 | B,2 F,2 D,2 F,2 B,,4",
      keys: {[1, 3] => "B major"},
      numerals: {1 => ["I", "~IV", ["E major: ~I", "~IV"]], 2 => ["~V7", nil, nil], 3 => ["I", nil, "V7"], 4 => ["I", nil, nil]},
      differences: {
        [2, 1] => ["vii°6/V in E major", "p. 53: key reading: he reads B major from bar 1 beat 3; the reader stays in E major, and with no F sharp in the beat names the leading tone triad inside his V7"],
        [2, 2] => ["V in E major", "p. 53: key reading: he reads B major from bar 1 beat 3; the reader stays in E major, and takes the bass B, between C sharp and A sharp, for a root"],
        [2, 3] => ["V65/V in E major", "p. 53: key reading: the same chord, his V7 in B major; the reader stays in E major"],
        [3, 1] => ["V in E major", "p. 53: key reading: the same chord, his I in B major; the reader stays in E major"],
        [3, 2] => ["V6 in E major", "p. 53: key reading: the same chord, his I in B major; the reader stays in E major"],
        [3, 3] => ["V7/V in E major", "p. 53: key reading: the same chord, his V7 in B major; the reader stays in E major"],
        [4, 1] => ["V in E major", "p. 53: key reading: the same chord, his I in B major; the reader stays in E major"],
        [4, 2] => ["V6 in E major", "p. 53: key reading: the same chord, his I in B major; the reader stays in E major"],
        [4, 3] => ["V in E major", "p. 53: key reading: the same chord, his I in B major; the reader stays in E major"]
      }
    ),
    Example.new(
      page: 56, label: "Ch. 5 Ex. 11a", source: "Kennan, C sharp as the third of V/ii",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "c ^c | d", lower: "E, A, | F,",
      numerals: {1 => %w[I6 V/ii], 2 => ["ii6"]}
    ),
    Example.new(
      page: 56, label: "Ch. 5 Ex. 11b", source: "Kennan, C sharp as the third of V/ii",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "c ^c | d", lower: "E, G, | F,",
      numerals: {1 => %w[I6 V42/ii], 2 => ["ii6"]},
      differences: {
        [1, 2] => ["vii°64/ii in C major", "p. 56: dominant twin: C sharp over G, the tritone that to him \"suggests the characteristic dominant quality more definitely\"; with no A the reader names the leading tone triad"]
      }
    ),
    Example.new(
      page: 56, label: "Ch. 5 Ex. 11c", source: "Kennan, C sharp as the third of V/ii",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "c ^c | d", lower: "A, G, | F,",
      numerals: {1 => %w[vi V42/ii], 2 => ["ii6"]}
    ),
    Example.new(
      page: 56, label: "Ch. 5 Ex. 11d", source: "Kennan, C sharp as the third of V/ii",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "c ^c | d", lower: "C/ E,/ A,/ G,/ | F,/ D,/",
      numerals: {1 => %w[I V7/ii], 2 => ["ii6"]}
    ),
    Example.new(
      page: 56, label: "Ch. 5 Ex. 12a", source: "Kennan, B flat as the seventh of V/IV",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "C E | F", lower: "C, _B,, | A,,",
      numerals: {1 => %w[I V42/IV], 2 => ["IV6"]}
    ),
    Example.new(
      page: 56, label: "Ch. 5 Ex. 12b", source: "Kennan, B flat as the seventh of V/IV",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "C/ D/ E/ C/ | F", lower: "C, _B,, | A,,",
      numerals: {1 => %w[I V42/IV], 2 => ["IV6"]}
    ),
    Example.new(
      page: 57, label: "Ch. 5 Ex. 13", source: "Anon., Menuet from the Little Notebook for Anna Magdalena Bach",
      key: "C minor", meter: "3/4", unit: "1/4",
      upper: "G A =A | B =B c | =B c d | e =e f | d e =e | f ^f g | G =f/ e/ d/ e/ | c3",
      lower: "C, F, E, | D, G, E, | D, C, =B,, | C, _B,, =A,, | =B,, C, _B,, | =A,, _A,, G,, | E, F, G, | C,3",
      numerals: {1 => [nil, nil, "V42/VII"], 2 => ["VII6", NONE], 4 => [nil, "V42/IV", "IV6"], 5 => [NONE, nil, "V42/IV"], 6 => ["IV6", "It+6", NONE]},
      differences: {
        [2, 1] => ["ambiguous: v64 or VII6 in C minor", "p. 57: too close to call: B flat over D; his VII6 is the rival, level with v64"],
        [6, 2] => ["ambiguous: iv6 or VI in C minor", "p. 57: outside the vocabulary: the augmented sixth, F sharp over A flat; F sharp, foreign to the key, stops the reader naming the beat"]
      }
    ),
    Example.new(
      page: 57, label: "Ch. 5 Ex. 14a", source: "Kennan, vii°7/ii in 1:1, \"doubtful\"",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "c _B | A", lower: "C, ^C, | D,",
      numerals: {1 => %w[I vii°7/ii], 2 => ["ii"]}
    ),
    Example.new(
      page: 57, label: "Ch. 5 Ex. 14b", source: "Kennan, vii°7/ii in 1:1, \"unusable\"",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "c ^c | d", lower: "C _B, | A,",
      numerals: {1 => %w[I ~vii°7/ii], 2 => ["ii64"]},
      differences: {
        [2, 1] => ["ambiguous: ii64 or viiø42 in C major", "p. 57: six-four reading: D over A, the resolution he calls unusable; his ii64 leads, level with its rival"]
      }
    ),
    Example.new(
      page: 57, label: "Ch. 5 Ex. 14c", source: "Kennan, vii°7/ii in 2:1, \"possible\"",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "E/ c/ _B/ G/ | F/ A/", lower: "C, ^C, | D,",
      numerals: {1 => %w[I vii°7/ii], 2 => ["ii"]}
    ),
    Example.new(
      page: 57, label: "Ch. 5 Ex. 14d", source: "Kennan, vii°7/ii in 2:1, \"possible\"",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "c ^c | d", lower: "z/ E,/ _B,/ G,/ | F,/ A,/",
      numerals: {1 => %w[~I ~vii°7/ii], 2 => ["~ii"]}
    ),
    Example.new(
      page: 58, label: "Ch. 5 Ex. 15a", source: "Kennan, a chromatic line in 1:1",
      key: "Db major", meter: "4/2", unit: "1/2",
      upper: "d c d _c | B e c f | d =d e B | A c d2", lower: "D E F F, | G, =G, A, =A, | B, _A, G, =G, | A, A,, D,2",
      numerals: {
        1 => ["I", %w[vii°6 V64], "I6", "V65/IV"], 2 => %w[IV V6/V V V6/vi], 3 => %w[vi V42/ii ii6 V6/V], 4 => ["V", nil, "I", nil]
      },
      differences: {
        [1, 4] => ["vii°/IV in D♭ major", "p. 58: dominant twin: C flat over F with no D flat; he names V65/IV, the reader the leading tone triad inside it"],
        [3, 4] => ["vii°/V in D♭ major", "p. 58: dominant twin: B flat over G with no E flat; he names V6/V, the reader the leading tone triad inside it"]
      }
    ),
    Example.new(
      page: 58, label: "Ch. 5 Ex. 15b", source: "Kennan, a chromatic line in 2:1",
      key: "E minor", meter: "4/4", unit: "1/8",
      upper: "G F E ^D E B e =d | c A B c d e d c | B G A B c d c _B | A G =F E ^D c B A | G F E ^D E4",
      lower: "E,2 F,2 G,2 ^G,2 | A,2 =G,2 F,2 D,2 | G,2 =F,2 E,2 C,2 | =F,2 A,,2 B,,2 ^D,2 | E,8",
      numerals: {
        1 => ["i", %w[vii°6 V64], "i6", "V65/iv"], 2 => ["iv", "iv42", "V6/iii", %w[V/iii V7/iii]],
        3 => ["III", "III42", "V6/N", %w[V/N V7/N]], 4 => %w[N N6 V V6], 5 => ["i", nil, nil, nil]
      },
      differences: {
        [1, 2] => ["iiø7 in E minor", "p. 58: gap in the reader: E on the beat over F sharp passes to D sharp, his chord tone; the reader keeps the E and reads iiø7"],
        [2, 2] => ["III in E minor", "p. 58: one chord held through other notes: he holds iv while the bass passes through its seventh, G; the reader takes G for a root"],
        [2, 3] => ["VII6 in E minor", "p. 58: another numeral for the same chord: D major is the key's own VII, which he names V of III"],
        [2, 4] => ["VII in E minor", "p. 58: another numeral for the same chord: D major is the key's own VII, which he names V of III"],
        [3, 2] => ["viiø43/VI in E minor", "p. 58: dominant twin: his III42 is the dominant seventh of VI; with A and B over F natural and no G the reader names the leading tone seventh inside it"],
        [3, 3] => ["VI6 in E minor", "p. 58: another numeral for the same chord: C major is the key's own VI, which he names V of the Neapolitan"],
        [3, 4] => ["VI in E minor", "p. 58: another numeral for the same chord: C major is the key's own VI, which he names V of the Neapolitan"],
        [4, 1] => ["V42/VI in E minor", "p. 58: outside the vocabulary: the Neapolitan, A and G over F natural, named as the nearest chord the key allows"],
        [4, 2] => ["ambiguous: iv or IV in E minor", "p. 58: outside the vocabulary: the Neapolitan sixth; F natural, foreign to the key and to iv, stops the reader naming the beat"],
        [4, 4] => ["V65 in E minor", "p. 58: figure: he figures the triad; the reader counts the A over D sharp as its seventh"]
      }
    ),
    Example.new(
      page: 67, label: "Ch. 6 Ex. 15", source: "Kennan, a suspension prepared by an essential augmented fourth",
      key: "C major", meter: "2/4", unit: "1/4",
      upper: "z B- | B c", lower: "z F | E2",
      numerals: {1 => [nil, "V42"], 2 => ["I6", nil]},
      differences: {
        [2, 1] => ["iii in C major", "p. 67: gap in the reader: B is a suspension to him, resolving up to C over E; the reader knows no suspension and reads B over E as iii"]
      }
    ),
    Example.new(
      page: 71, label: "Ch. 6 Ex. 24a", source: "Kennan, a tied note as chord tone on both beats",
      key: "C major", meter: "2/4", unit: "1/8",
      upper: "e2 c2", lower: "z C- C E",
      numerals: {1 => ["I", nil]}
    ),
    Example.new(
      page: 71, label: "Ch. 6 Ex. 24b", source: "Kennan, a tied note as chord tone of two chords",
      key: "C major", meter: "2/4", unit: "1/8",
      upper: "z e- e c", lower: "C2 A,2",
      numerals: {1 => %w[I vi]}
    )
  ].freeze

  # Ch. 4 Ex. 19, p. 47: consecutive fifths whose second is unessential. He
  # prints no numerals under it, so no reading of his is compared.
  SCARLATTI_K377 = Example.new(
    page: 47, label: "Ch. 4 Ex. 19", source: "Scarlatti, Sonata K. 377",
    key: "B minor", meter: "2/4", unit: "1/16",
    upper: "z6 B2 | c2 d e d2 c2 | ^a2 b2- b =a g f | e g f e d c B ^A | B2",
    lower: "z6 B,2 | E2 G2 F2 E2 | D2 C2 D2 B,2 | E2 G2 F2 E2 | D2"
  )
end
