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
  # No. 1, bar 8, beat 4: D5 then C5 over C4 then D4. The lower voice's C4 is
  # a neighbor between two D4s, and returns under C5, the seventh of the
  # dominant of G: an essential seventh in a line that moves by step. The gem
  # names no chord.
  #
  # No. 1, bar 21: C5 over G3, leapt to from D4 and left for F4 before the B4
  # it resolves to. A compound line, the fourth over the dominant resolving in
  # its upper strand.
  #
  # No. 4, bar 17: F4 over C2, the fixture's last note. It anticipates the F4
  # of bar 18, which the fixture stops short of.
  unexplained = {
    "No. 1" => [%w[8:4:000 8:4:480 21:4:240], %w[8:4:000 8:4:480]],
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
    it "faults nothing but the dissonances named above and one direct fifth" do
      faults = [guidelines::EighteenthCenturyDissonanceTreatment, guidelines::AvoidDirectPerfectConsonances]

      expect(voices.map { |voice| faulted_guidelines(voice) }).to eq [faults, faults]
    end

    # What the guide is for: species rules mark Bach's accented dissonances
    # throughout.
    it "marks three notes of the upper voice where free species treatment marks more than forty" do
      upper = voices.first

      expect(marked_positions(guidelines::FreeDissonanceTreatment, upper).length).to be > 40
      expect(marked_positions(guidelines::EighteenthCenturyDissonanceTreatment, upper).length).to eq 3
    end

    it "spreads those three marks over its twenty-two bars" do
      fitness = assess(guidelines::EighteenthCenturyDissonanceTreatment, voices.first).fitness

      expect(fitness).to be_within(0.001).of(HeadMusic::PENALTY_FACTOR**(3 / 2.2))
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
    # OutlineChordsWithLeaps: three of 541 pairs of leaps in one direction.
    # No. 2, bar 20, lower: E flat, A, D falling into bar 21. No. 8, bar 15,
    # upper: the repeated A falls a seventh to B flat and on to G as the
    # figure moves down a step. No. 11, bar 13, lower: A flat, B, G falling,
    # the ninth, third, and root of a dominant ninth chord, which the rule's
    # vocabulary of seventh chords does not hold.
    #
    # AvoidParallelPerfectWithinBar: three. No. 6, bar 30: fifths a beat
    # apart, A sharp over D sharp and then D sharp over G sharp on the next
    # downbeat, as the sequence falls. No. 13, bar 13: octaves on B and then
    # on E at the cadence in E minor, one note of the upper voice's dominant
    # arpeggio between them. No. 14, bar 2: a fifth on the upper voice's
    # passing thirty-second F, and a fifth again on the beat that follows.
    #
    # AvoidDoubledLeadingTone: two, both where the music has left the key the
    # rule reads the leading tone from. No. 6, bar 32: D sharp in both voices
    # on the downbeat, the fifth of G sharp minor. No. 12, bar 9: the upper
    # voice holds G sharp through the second half of the bar and the lower
    # voice strikes it on the fourth beat, the fifth of C sharp minor.
    #
    # KeepOneVoiceMoving: three, each a dotted eighth where sixteenths have
    # been running. No. 2, bars 2 and 12: the last beat of the subject, under
    # which the other voice is silent or holds. Bach writes an ornament on
    # the note, which the fixture leaves out and which keeps the motion
    # going. No. 3, bar 58: over a quarter on the dominant, before the last
    # bar. Kennan prints the bar among his final cadences (p. 28, Example
    # 16c), but the motion he lets stop is the tonic's, so the mark stands.
    #
    # AvoidDirectPerfectConsonances: seven, each named by the note both voices
    # leave. No. 1, into bar 2, and No. 3, into bars 5 and 42: the upper voice
    # steps up and the lower leaps up a fifth, into a fifth on the downbeat,
    # the move Kennan allows into an octave. No. 4, into bar 36: both voices
    # leap up to a fifth. No. 10, bar 13: both fall to an octave on A, and bar
    # 26: both leap up to one. No. 11, bar 9: both fall to a fifth on D.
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
      AvoidDoubledLeadingTone: {
        6 => [["32:1:000"], ["32:1:000"]],
        12 => [["9:7:000"], ["9:10:000"]]
      },
      AvoidDirectPerfectConsonances: {
        1 => [["1:4:480"], ["1:4:480"]],
        3 => [["4:3:240", "41:3:240"], ["4:3:240", "41:3:240"]],
        4 => [["35:3:000"], ["35:3:000"]],
        10 => [["13:6:000", "26:3:000"], ["13:6:000", "26:3:000"]],
        11 => [["9:2:480"], ["9:2:480"]]
      },
      KeepOneVoiceMoving: {
        2 => [["2:4:000", "12:4:000"], ["2:4:000", "12:4:000"]],
        3 => [["58:2:000"], ["58:2:000"]]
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
  end
end
