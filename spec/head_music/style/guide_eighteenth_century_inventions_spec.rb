require "spec_helper"

# Seven passages from Bach's two-part inventions, from the Bach-Gesellschaft
# text, graded as eighteenth-century counterpoint. Each named exception was
# read in the score.
#
# No. 1, BWV 772, whole: music_xml/bach_invention_01.head_music.musicxml, the
# gem's render of lily_pond/bach_invention_01.ly.
#
# Nos. 4 (BWV 775), 8 (BWV 779), and 10 (BWV 781): kern/bach_invention_NN_opening.krn
# (bars 1-17, 1-9, and 1-8) and kern/bach_invention_NN_close.krn (bars 49-52,
# 32-34, and 30-32, each numbered from 1 in its fixture), transcribed from the
# Mutopia Project's LilyPond sources (Allen Garvin, public domain) and written
# by the gem's kern writer. Notes and rests only.
#
# The background craft is read in all fifteen inventions, whole:
# kern/bach_invention_NN.krn, whose sources are named in
# notation/kern_invention_fixtures_spec.rb.
describe HeadMusic::Style::Guide do
  fixtures = File.expand_path("../../fixtures/notation", __dir__)
  kern = ->(name) { -> { HeadMusic::Notation::Kern.parse(File.read(File.join(fixtures, "kern", "bach_invention_#{name}.krn"))) } }

  flows = {
    "No. 1" => -> { HeadMusic::Notation::MusicXML.parse(File.read(File.join(fixtures, "music_xml", "bach_invention_01.head_music.musicxml"))) },
    "No. 4, opening" => kern.call("04_opening"),
    "No. 8, opening" => kern.call("08_opening"),
    "No. 10, opening" => kern.call("10_opening"),
    "No. 4, close" => kern.call("04_close"),
    "No. 8, close" => kern.call("08_close"),
    "No. 10, close" => kern.call("10_close")
  }
  closes = ["No. 4, close", "No. 8, close", "No. 10, close"]
  endings = ["No. 1", *closes]

  let(:guidelines) { HeadMusic::Style::Guidelines }
  let(:guide) { described_class.get!("eighteenth_century_counterpoint") }

  # Upper voice first.
  def voices_of(flow)
    flow.voices.sort_by { |voice| -voice.notes.sum { |note| note.pitch.to_i } / voice.notes.length.to_f }
  end

  def marked_positions(guideline, voice)
    assess(guideline, voice).marks.map { |mark| mark.start_position.to_s }
  end

  def faulted_guidelines(voice)
    guide.assess(voice).assessments.flat_map(&:guide_item_assessments).reject(&:adherent?).map(&:guideline)
  end

  # Every dissonance the guideline cannot explain in the seven passages, upper
  # voice then lower.
  #
  # No. 1, bar 8, beat 4, is no longer among them: D5 then C5 over C4 then
  # D4, each voice stepping to its note and leaping from it. HarmonyReader
  # names the beat V4/2 in G major, and the four notes are its root and its
  # seventh, with A4 beside them: an essential second and seventh.
  #
  # No. 1, bar 21: C5 over G3, leapt to from D4 and left for F4 before the B4
  # it resolves to. A compound line, the fourth over the dominant resolving in
  # its upper strand. The reader names the beat V7, and C5 is no part of it.
  #
  # No. 4, bar 17: F4 over C2, the fixture's last note. It anticipates the F4
  # of bar 18, which the fixture stops short of.
  unexplained = {
    "No. 1" => [%w[21:4:240], []],
    "No. 4, opening" => [%w[17:3:240], []]
  }

  flows.each do |name, load|
    context "with #{name}" do
      let(:flow) { load.call }
      let(:voices) { voices_of(flow) }

      it "finds every note value and its placement in style" do
        marks = voices.map { |voice| marked_positions(guidelines::AllowEighteenthCenturyRhythmicValues, voice) }

        expect(marks).to eq [[], []]
      end

      it "leaves unexplained exactly the dissonances named above" do
        marks = voices.map { |voice| marked_positions(guidelines::EighteenthCenturyDissonanceTreatment, voice) }

        expect(marks).to eq unexplained.fetch(name, [[], []])
      end

      if endings.include?(name)
        it "hears the authentic cadence" do
          expect(voices.map { |voice| assess(guidelines::AuthenticCadence, voice).marks }).to eq [[], []]
        end
      else
        it "hears no cadence where the passage stops in mid-phrase" do
          expect(voices.map { |voice| assess(guidelines::AuthenticCadence, voice).marks.length }).to eq [1, 1]
        end
      end

      if closes.include?(name)
        it "grades both voices perfectly" do
          assessments = voices.map { |voice| guide.assess(voice) }

          expect(assessments.map(&:fitness)).to eq [1.0, 1.0]
          expect(assessments).to all be_adherent
        end
      end
    end
  end

  context "with No. 1 whole" do
    let(:voices) { voices_of(flows.fetch("No. 1").call) }

    # The direct fifth is the one into bar 2, named with the background craft
    # below.
    it "faults nothing but the dissonance named above, in the upper voice, and one direct fifth" do
      direct = guidelines::AvoidDirectPerfectConsonances

      expect(voices.map { |voice| faulted_guidelines(voice) }).to eq [[guidelines::EighteenthCenturyDissonanceTreatment, direct], [direct]]
    end

    # What the guide is for: species rules mark Bach's accented dissonances
    # throughout.
    it "marks one note of the upper voice where free species treatment marks more than forty" do
      upper = voices.first

      expect(marked_positions(guidelines::FreeDissonanceTreatment, upper).length).to be > 40
      expect(marked_positions(guidelines::EighteenthCenturyDissonanceTreatment, upper).length).to eq 1
    end

    it "spreads that mark over its twenty-two bars" do
      fitness = assess(guidelines::EighteenthCenturyDissonanceTreatment, voices.first).fitness

      expect(fitness).to be_within(0.001).of(HeadMusic::PENALTY_FACTOR**(1 / 2.2))
    end
  end

  describe "asked for an imitative opening and a sequence" do
    asked_for = %i[ImitativeOpening SequentialPassage AvoidOverlongSequences]

    def faults(voice, **options)
      guide.with(**options).assess(voice).assessments.flat_map(&:guide_item_assessments).reject(&:adherent?)
    end

    def faults_of(guideline, voices, **options)
      voices.map { |voice| faults(voice, **options).select { |fault| fault.guideline == guideline } }
    end

    # Nil where the guide does not hold the item, which reports no fault either.
    def fitnesses_of(items, voices, **options)
      voices.map do |voice|
        assessed = guide.with(**options).assess(voice).assessments.flat_map(&:guide_item_assessments)
        items.map { |item| assessed.detect { |assessment| assessment.guideline == guidelines.const_get(item) }&.fitness }
      end
    end

    ["No. 4, opening", "No. 8, opening", "No. 10, opening"].each do |name|
      it "finds both in #{name}" do
        voices = voices_of(flows.fetch(name).call)

        expect(fitnesses_of(asked_for, voices, imitation: {}, sequence: {})).to eq [[1.0, 1.0, 1.0]] * 2
      end
    end

    it "takes the tonal answer of No. 10 in full" do
      voices = voices_of(flows.fetch("No. 10, opening").call)

      expect(fitnesses_of(%i[ImitativeOpening], voices, imitation: {kind: :tonal})).to eq [[1.0], [1.0]]
    end

    it "names the kind of answer in No. 10 where a real one is asked for" do
      voices = voices_of(flows.fetch("No. 10, opening").call)
      keys = faults_of(guidelines::ImitativeOpening, voices, imitation: {kind: :real}).map { |found| found.map(&:violation_key) }

      expect(keys).to eq [["guidelines.imitative_opening.violations.missed_kind"]] * 2
    end

    context "with No. 1 whole" do
      let(:voices) { voices_of(flows.fetch("No. 1").call) }

      # Bars 3 to 4 of the upper voice and 11 to 12 of the lower state the
      # inverted motive four times.
      it "finds both where four statements are allowed" do
        expect(fitnesses_of(asked_for, voices, imitation: {}, sequence: {statements: 3, limit: 4})).to eq [[1.0, 1.0, 1.0]] * 2
      end

      it "marks each voice's fourth statement at Kennan's limit of three" do
        marks = faults_of(guidelines::AvoidOverlongSequences, voices, sequence: {}).map do |found|
          found.flat_map(&:marks).map { |mark| mark.start_position.to_s }
        end

        expect(marks).to eq [%w[4:3:240], %w[12:3:240]]
      end

      it "sets no limit where the exercise asks for none, and still finds the sequence" do
        expect(fitnesses_of(%i[SequentialPassage AvoidOverlongSequences], voices, sequence: {limit: nil})).to eq [[1.0, nil]] * 2
      end

      # The lower voice answers at the octave in bar 1.
      it "names the kind of answer where a tonal one is asked for" do
        keys = faults_of(guidelines::ImitativeOpening, voices, imitation: {kind: :tonal}).map { |found| found.map(&:violation_key) }

        expect(keys).to eq [["guidelines.imitative_opening.violations.missed_kind"]] * 2
      end
    end
  end

  # The fifteen inventions whole: No. 1 as above, and Nos. 2 to 15 in
  # kern/bach_invention_NN.krn, whose sources kern_invention_fixtures_spec.rb
  # gives. Each background item is read in all fifteen, and every mark it
  # makes on Bach is named here, upper voice then lower, by where it begins.
  describe "the background craft, in the fifteen inventions whole" do
    whole = (2..15).to_h { |number| [number, kern.call(format("%02d", number))] }.merge(1 => flows.fetch("No. 1"))
    read = Hash.new { |held, number| held[number] = whole.fetch(number).call }

    # AvoidAugmentedSeconds: none. Nos. 9 and 13 hold thirteen augmented
    # seconds between them, each inside a broken diminished seventh chord.
    #
    # AvoidConsecutiveLargeLeaps: none.
    #
    # OutlineChordsWithLeaps: three of 542 pairs of leaps in one direction.
    # No. 2, bar 20, lower: E flat, A, D falling into bar 21. No. 8, bar 15,
    # upper: the repeated A falls a seventh to B flat and on to G as the
    # figure moves down a step. No. 11, bar 13, lower: A flat, B, G falling,
    # the ninth, third, and root of a dominant ninth chord, which the rule's
    # vocabulary of seventh chords does not hold.
    #
    # AvoidParallelPerfectWithinBar: three, each read again with the chords
    # HarmonyReader names, and kept. Fifths are released only when the second
    # is unessential (Kennan, p. 47). No. 6, bar 30: fifths a beat apart, A
    # sharp over D sharp and then D sharp over G sharp on the next downbeat,
    # as the sequence falls. The second is the root and fifth of the tonic of
    # G sharp minor, after its dominant. No. 13, bar 13: octaves on B and then
    # on E at the cadence in E minor, one note of the upper voice's dominant
    # arpeggio between them. Octaves are not released. No. 14, bar 2: a fifth
    # on the upper voice's passing thirty-second F, and a fifth again on the
    # beat that follows. It is the first that is unessential: the second, B
    # flat over E flat, is the root and fifth of IV.
    #
    # AvoidDoubledLeadingTone: none. The rule reads the leading tone of the
    # key in force in each bar, so the D sharp doubled in No. 6, bar 32, is
    # the fifth of G sharp minor and the G sharp doubled in No. 12, bar 9, the
    # second degree of F sharp minor. Read from the signature, each was marked.
    #
    # KeepOneVoiceMoving: two, each a dotted eighth where sixteenths have
    # been running. No. 2, bars 2 and 12: the last beat of the subject. In
    # bar 2 the other voice is silent, and in bar 12 it strikes a dotted
    # eighth of its own. Bach writes an ornament on the subject's note, which
    # the fixture leaves out and which keeps the motion going. The dotted
    # eighth over a quarter in No. 3, bar 58, falls within a bar of the final
    # arrival and is not measured.
    #
    # AvoidDirectPerfectConsonances: seven, each named by the earlier of the
    # two notes the voices leave. No. 1, into bar 2, and No. 3, into bars 5
    # and 42: the upper voice steps up and the lower leaps up a fifth, into a
    # fifth on the downbeat, the move Kennan allows into an octave. No. 4,
    # into bar 36: both voices leap up to a fifth. No. 10, bar 13: both fall
    # to an octave on A, and bar 26: both leap up to one. No. 11, bar 9: both
    # fall to a fifth on D.
    departures = {
      AvoidAugmentedSeconds: {},
      AvoidConsecutiveLargeLeaps: {},
      OutlineChordsWithLeaps: {
        2 => [[], ["20:3:720"]],
        8 => [["15:3:720"], []],
        11 => [[], ["13:2:720"]]
      },
      AvoidParallelPerfectWithinBar: {
        6 => [["30:3:000"], ["30:3:000"]],
        13 => [["13:2:480"], ["13:2:480"]],
        14 => [["2:1:480"], ["2:1:480"]]
      },
      AvoidDoubledLeadingTone: {},
      AvoidDirectPerfectConsonances: {
        1 => [["1:4:480"], ["1:4:480"]],
        3 => [["4:3:240", "41:3:240"], ["4:3:240", "41:3:240"]],
        4 => [["35:3:000"], ["35:3:000"]],
        10 => [["13:6:000", "26:3:000"], ["13:6:000", "26:3:000"]],
        11 => [["9:2:480"], ["9:2:480"]]
      },
      KeepOneVoiceMoving: {
        2 => [["2:4:000", "12:4:000"], ["2:4:000", "12:4:000"]]
      }
    }

    departures.each do |item, marked|
      (1..15).each do |number|
        it "finds #{marked.key?(number) ? "the named departures from" : "nothing against"} #{item} in No. #{number}" do
          marks = voices_of(read[number]).map { |voice| marked_positions(guidelines.const_get(item), voice) }

          expect(marks).to eq marked.fetch(number, [[], []])
        end
      end
    end

    # EighteenthCenturyDissonanceTreatment marks the fifteen 93 times, upper
    # voice and lower together. It marked them 114 times while a fourth, minor
    # seventh, or major second off the strong beat was excused by its leaps,
    # each note reached and left by one. Now the chord HarmonyReader names
    # excuses it, and the leaps only where the reader names none.
    #
    # 27 marks went, each read in the score and found between two chord
    # tones: the seconds and sevenths of a dominant seventh chord in No. 1,
    # bar 8; No. 9, bar 22; No. 12, bars 10, 13, and 14; No. 14, bar 8; and
    # No. 15, bar 10; and fourths over a bass that has sounded the root in
    # No. 5, bar 23; No. 6, bar 29; No. 10, bar 14; No. 13, bar 6; and No. 14,
    # bars 6, 8, 16, and 17.
    #
    # 7 came, each between notes that leap, on a beat the reader names:
    #
    # - No. 8, bars 20, 24, and 25, in both voices: a compound line. The lower
    #   voice strikes D4, D3, or C3 again and again, and beneath it a second
    #   strand moves by step, E3 between two F3s, A2 from G2 to B flat 2, G2
    #   from F2 to A2. The note between is a seventh or a fourth under the
    #   upper voice, and no part of the chord the reader names.
    # - No. 7, bar 16: E5 over the dominant pedal B2, a tonic six-four above
    #   it. The reader names the beat V.
    #
    # One more went when the second and seventh were let stand on a strong
    # beat: D4 over E3 on the downbeat of No. 4, bar 31, the seventh of the
    # dominant seventh over its pedal, with G sharp two beats on.
    #
    # An eighth, G4 over A2 in No. 12, bar 16, was a misreading and is gone:
    # the reader took the dominant seventh of D for the tonic there until a
    # note outside the key came to cost the chord that leaves it out.
    #
    # Where the reader names no chord the leaps still excuse, as they did:
    # No. 6, bar 12 (vi6 or IV6/4); No. 12, bar 5, twice (vi7 or I); and
    # No. 13, bar 22 (i6 or III) are unmarked before and after.
    #
    # The 86 others outside No. 1 have not been read.
    describe "the dissonances left unexplained" do
      counts = {
        1 => [1, 0], 2 => [1, 1], 3 => [8, 6], 4 => [4, 2], 5 => [0, 0], 6 => [2, 2], 7 => [4, 0], 8 => [6, 6],
        9 => [1, 1], 10 => [0, 0], 11 => [0, 0], 12 => [1, 1], 13 => [7, 4], 14 => [6, 0], 15 => [16, 13]
      }
      newly_marked = {
        7 => [%w[16:2:000], []],
        8 => [%w[20:2:480 24:2:480 25:2:480]] * 2
      }
      left_to_the_leaps = {
        6 => [%w[12:3:240], []],
        12 => [%w[5:8:000 5:11:000]] * 2,
        13 => [%w[22:3:480]] * 2
      }
      released = {
        1 => [%w[8:4:000 8:4:480]] * 2,
        4 => [%w[31:1:000], []],
        5 => [[], %w[23:1:240]],
        6 => [%w[29:3:000]] * 2,
        9 => [%w[22:2:000]] * 2,
        10 => [[], %w[14:3:000]],
        12 => [%w[10:12:000 13:4:240 14:4:240]] * 2,
        13 => [[], %w[6:3:240]],
        14 => [%w[8:2:480 16:4:720 17:4:720], %w[6:3:720 8:2:240 8:2:480 16:4:720 17:4:720]],
        15 => [%w[10:3:480]] * 2
      }

      it "counts 93 marks" do
        expect(counts.values.flatten.sum).to eq 93
      end

      # Each invention is assessed once, for every example that reads its marks.
      assessed = {}
      define_method(:marks_in) do |number|
        assessed[number] ||= voices_of(read[number]).map { |voice| marked_positions(guidelines::EighteenthCenturyDissonanceTreatment, voice) }
      end

      def marks_among(number, named)
        marks_in(number).zip(named).map { |found, positions| found & positions }
      end

      counts.each do |number, count|
        it "marks No. #{number} #{count.sum} times" do
          expect(marks_in(number).map(&:length)).to eq count
        end
      end

      newly_marked.each do |number, named|
        it "marks the notes named above in No. #{number}" do
          expect(marks_among(number, named)).to eq named
        end
      end

      unmarked = {
        "no longer marks the chord tones" => released,
        "still excuses by their leaps, on beats the reader does not name, the notes" => left_to_the_leaps
      }
      unmarked.each do |claim, table|
        table.each do |number, named|
          it "#{claim} of No. #{number}" do
            expect(marks_among(number, named)).to eq [[], []]
          end
        end
      end
    end
  end
end
