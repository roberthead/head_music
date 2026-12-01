require "spec_helper"

# The sequences of four of Bach's two-part inventions, from the
# Bach-Gesellschaft text, each read in the score.
#
# No. 1, BWV 772, whole: music_xml/bach_invention_01.head_music.musicxml, the
# gem's render of lily_pond/bach_invention_01.ly.
#
# Nos. 4 (BWV 775, bars 1-17), 8 (BWV 779, bars 1-9), and 10 (BWV 781, bars
# 1-8): kern/bach_invention_NN_opening.krn, transcribed from the Mutopia
# Project's LilyPond sources (Allen Garvin, public domain) and written by the
# gem's kern writer. Notes and rests only.
describe HeadMusic::Analysis::SequenceFinder do
  fixtures = File.expand_path("../../fixtures/notation", __dir__)

  flows = {
    1 => -> { HeadMusic::Notation::MusicXML.parse(File.read(File.join(fixtures, "music_xml", "bach_invention_01.head_music.musicxml"))) },
    4 => -> { HeadMusic::Notation::Kern.parse(File.read(File.join(fixtures, "kern", "bach_invention_04_opening.krn"))) },
    8 => -> { HeadMusic::Notation::Kern.parse(File.read(File.join(fixtures, "kern", "bach_invention_08_opening.krn"))) },
    10 => -> { HeadMusic::Notation::Kern.parse(File.read(File.join(fixtures, "kern", "bach_invention_10_opening.krn"))) }
  }

  let(:finder) { described_class.new(flow) }
  let(:upper) { flow.voices.min_by { |voice| voice.notes.first.position } }
  let(:lower) { (flow.voices - [upper]).first }

  def found_in(voice, position)
    finder.in(voice).detect { |sequence| sequence.position.to_s == position }
  end

  def facts(sequence)
    {
      span: [sequence.position, sequence.end_position].map(&:to_s),
      model: sequence.model.notes.map { |note| note.pitch.to_s }.join(" "),
      offset: [sequence.offset, sequence.offset_in_bars],
      step: [sequence.step.name, sequence.step_direction],
      statements: sequence.statements.map { |statement| statement.position.to_s },
      in_key: sequence.in_key?,
      kind: sequence.kind,
      match: sequence.match,
      moves_with: sequence.companions.map { |companion| companion.statements.map { |statement| sequence.statements.index(statement) + 1 } }
    }
  end

  [
    # The inverted motive four times, each a third lower, over eighths that
    # fall the same way. Four statements: Bach passes Kennan's limit.
    [1, :upper, "bars 3 to 4, the model beginning off the beat", {
      span: %w[3:1:240 5:1:480], model: "A5 G5 F5 E5 G5 F5 A5 G5", offset: [Rational(1, 2), Rational(1, 2)],
      step: ["major third", :descending], statements: %w[3:1:240 3:3:240 4:1:240 4:3:240], in_key: false, kind: :free,
      moves_with: [[1, 2, 3]]
    }],
    [1, :lower, "bars 3 to 4, the eighths under it", {
      span: %w[3:1:480 4:3:480], model: "B3 C4 D4 E4", offset: [Rational(1, 2), Rational(1, 2)],
      step: ["major third", :descending], statements: %w[3:1:480 3:3:480 4:1:480], in_key: false, kind: :free,
      moves_with: [[1, 2, 3]]
    }],
    # An eighth, a rest, and the inverted motive, restated a bar later. Bar
    # 11 begins a step higher again and goes on in eighths.
    [1, :upper, "bars 9 to 10, the bar restated a step higher", {
      span: %w[9:1:000 11:1:000], model: "B4 D5 C5 B4 A4 C5 B4 D5", offset: [1, 1],
      step: ["minor second", :ascending], statements: %w[9:1:000 10:1:000], in_key: false, kind: :free,
      moves_with: []
    }],
    [1, :lower, "bars 9 to 11, a third statement that breaks off", {
      span: %w[9:1:240 11:3:240], model: "G4 F4 E4 D4 F4 E4 G4 F4 E4 F4 D4 E4", offset: [1, 1],
      step: ["major second", :ascending], statements: %w[9:1:240 10:1:240 11:1:240], in_key: false, kind: :free,
      moves_with: [[1, 2]], match: (1 + 7 / 11.0) / 2
    }],
    # Begins on the note the sequence before it breaks off with.
    [1, :lower, "bars 11 to 12, four statements", {
      span: %w[11:1:240 13:1:480], model: "B♭4 A4 G4 F4 A4 G4 B♭4 A4", offset: [Rational(1, 2), Rational(1, 2)],
      step: ["minor third", :descending], statements: %w[11:1:240 11:3:240 12:1:240 12:3:240], in_key: false, kind: :free,
      moves_with: [[1, 2, 3]]
    }],
    [1, :upper, "bars 11 to 12, the eighths over it", {
      span: %w[11:1:480 12:3:480], model: "C♯5 D5 E5 F5", offset: [Rational(1, 2), Rational(1, 2)],
      step: ["major third", :descending], statements: %w[11:1:480 11:3:480 12:1:480], in_key: false, kind: :free,
      moves_with: [[1, 2, 3]]
    }],
    # Bar 14 begins C5 A5 G♯5 B5, which is not the figure a step lower.
    [1, :upper, "bar 13, a figure of four notes stated twice", {
      span: %w[13:3:000 14:1:000], model: "E5 D5 C5 E5", offset: [Rational(1, 4), Rational(1, 4)],
      step: ["major second", :descending], statements: %w[13:3:000 13:4:000], in_key: true, kind: :free,
      moves_with: []
    }],
    # The last three notes of that figure and the note after it, restated
    # from the second sixteenth of bar 14. Two statements, found by cutting
    # the line a note later; nothing in the score sets them apart.
    [1, :upper, "bars 13 to 14, a turn restated a sixth higher", {
      span: %w[13:4:240 14:2:240], model: "C5 B4 D5 C5", offset: [Rational(1, 4), Rational(1, 4)],
      step: ["major sixth", :ascending], statements: %w[13:4:240 14:1:240], in_key: false, kind: :real,
      moves_with: []
    }],
    # The inverted motive and the motive, each ending on a held note while
    # the other hand answers.
    [1, :upper, "bars 15 to 18, a two-bar model", {
      span: %w[15:1:240 19:1:240], model: "A5 G5 F5 E5 G5 F5 A5 G5 E5 F5 G5 A5 F5 G5 E5 F5", offset: [2, 2],
      step: ["major second", :descending], statements: %w[15:1:240 17:1:240], in_key: true, kind: :free,
      moves_with: []
    }],
    [1, :lower, "bars 15 to 19, the same model half a bar later", {
      span: %w[15:3:240 19:1:480], model: "E4 D4 C4 B3 D4 C♯4 E4 D4 A3 B3 C4 D4 B3 C4 A3 B3", offset: [2, 2],
      step: ["major second", :descending], statements: %w[15:3:240 17:3:240], in_key: false, kind: :free,
      moves_with: []
    }],
    # The motive on C, on E, and on G, the last leaping to C6 where the
    # model steps. Bar 18 states it on D, a step above the model: that pair
    # gives the statement on C to these three.
    [1, :upper, "bars 19 to 20, the motive rising by thirds", {
      span: %w[19:1:240 20:3:000], model: "C5 D5 E5 F5 D5 E5 C5 D5", offset: [Rational(1, 2), Rational(1, 2)],
      step: ["major third", :ascending], statements: %w[19:1:240 19:3:240 20:1:240], in_key: true, kind: :free,
      moves_with: [[1, 2]], match: (1 + 6 / 7.0) / 2
    }],
    # Eighths: A3, then B♭3 A3 G3 F3, D4 C4 B♭3 A3, F4 E4 D4. Four notes
    # down the scale and a leap of a sixth, from the second eighth of the
    # bar; the third statement stops short of the leap.
    [1, :lower, "bars 19 to 20, under the motive", {
      span: %w[19:1:480 20:3:000], model: "B♭3 A3 G3 F3", offset: [Rational(1, 2), Rational(1, 2)],
      step: ["major third", :ascending], statements: %w[19:1:480 19:3:480 20:1:480], in_key: false, kind: :free,
      moves_with: [[1, 2]], match: (1 + 2 / 3.0) / 2
    }],
    # The model starts on the second sixteenth of bar 5: bar 5's first note
    # is the motive's own, and bar 7's is not its transposition.
    [4, :upper, "bars 5 to 10, a two-bar model moving by step", {
      span: %w[5:1:240 11:1:240], model: "E5 F5 G5 A5 B♭5 C♯5 B♭5 A5 G5 F5 E5 F5", offset: [Rational(3, 4), 2],
      step: ["major second", :descending], statements: %w[5:1:240 7:1:240 9:1:240], in_key: false, kind: :free,
      moves_with: []
    }],
    [4, :upper, "bars 11 to 14", {
      span: %w[11:1:000 14:2:000], model: "D5 E5 F5 D5 E5 F5 G4", offset: [Rational(3, 4), 2],
      step: ["major second", :descending], statements: %w[11:1:000 13:1:000], in_key: true, kind: :free,
      moves_with: [[1, 2]]
    }],
    # Bars 15 to 16 restate the pattern a fourth lower, not a second, so
    # the sequence is bars 11 to 14.
    [4, :lower, "bars 11 to 14, ended by a change of step", {
      span: %w[11:1:000 15:1:000], model: "B♭3 G3 A3 B♭3 C4 D4 E3 D4 C4 B♭3 A3 G3", offset: [Rational(3, 4), 2],
      step: ["minor second", :descending], statements: %w[11:1:000 13:1:000], in_key: true, kind: :free,
      moves_with: [[1, 2]]
    }],
    # An eighth F5 on the downbeat, then sixteenths: four notes that turn,
    # twice a third lower, the last ending on the eighth of the next bar.
    # Read from the F5, the model would take in a note of another value.
    # The second restatement keeps two of the model's three moves.
    [8, :upper, "bar 2, the sixteenths after the downbeat", {
      span: %w[2:1:480 3:1:480], model: "E5 D5 C5 D5", offset: [Rational(1, 4), Rational(1, 3)],
      step: ["major third", :descending], statements: %w[2:1:480 2:2:480 2:3:480], in_key: true, kind: :free,
      match: (1 + 2 / 3.0) / 2, moves_with: []
    }],
    [8, :lower, "bar 3, the canon a bar later", {
      span: %w[3:1:480 4:1:480], model: "E4 D4 C4 D4", offset: [Rational(1, 4), Rational(1, 3)],
      step: ["major third", :descending], statements: %w[3:1:480 3:2:480 3:3:480], in_key: true, kind: :free,
      match: (1 + 2 / 3.0) / 2, moves_with: []
    }],
    # The four-note figure repeats at one pitch inside each bar and moves
    # only at the barline, so the model is the bar.
    [8, :upper, "bars 4 to 6, the model a bar and not a beat", {
      span: %w[4:1:000 7:1:000], model: (["A5 C6 B♭5 C6"] * 3).join(" "), offset: [Rational(3, 4), 1],
      step: ["major third", :descending], statements: %w[4:1:000 5:1:000 6:1:000], in_key: true, kind: :free,
      moves_with: [[2, 3]]
    }],
    # A canon: the lower voice is a bar behind.
    [8, :lower, "bars 5 to 7, the canon a bar later", {
      span: %w[5:1:000 8:1:000], model: (["A4 C5 B♭4 C5"] * 3).join(" "), offset: [Rational(3, 4), 1],
      step: ["major third", :descending], statements: %w[5:1:000 6:1:000 7:1:000], in_key: true, kind: :free,
      moves_with: [[1, 2]]
    }],
    [10, :upper, "bars 4 to 6", {
      span: %w[4:1:000 7:1:000], model: "E5 C5 A4 F♯4 A4 C5 E5 D5 C5", offset: [Rational(9, 8), 1],
      step: ["major second", :descending], statements: %w[4:1:000 5:1:000 6:1:000], in_key: true, kind: :free,
      moves_with: [[1, 2, 3]]
    }],
    [10, :lower, "bars 4 to 6, under the upper voice's", {
      span: %w[4:1:000 7:1:000], model: "C4 E4 C4 A3 C4 A3 F♯3 G3 A3", offset: [Rational(9, 8), 1],
      step: ["minor second", :descending], statements: %w[4:1:000 5:1:000 6:1:000], in_key: true, kind: :free,
      moves_with: [[1, 2, 3]]
    }]
  ].each do |number, voice_name, title, expected|
    context "with No. #{number}, #{voice_name} voice, #{title}" do
      let(:flow) { flows.fetch(number).call }
      let(:sequence) { found_in(send(voice_name), expected[:span].first) }

      it "finds the sequence the score shows" do
        expect(facts(sequence)).to eq({match: 1.0}.merge(expected))
      end
    end
  end

  context "with No. 1, the lower voice's third statement in bars 9 to 11" do
    let(:flow) { flows.fetch(1).call }
    let(:sequence) { found_in(lower, "9:1:240") }

    it "keeps eight of the model's twelve notes" do
      expect(sequence.statements.map(&:length)).to eq [12, 12, 8]
    end

    it "counts seven of the model's eleven moves" do
      expect(sequence.statements.map(&:match)).to eq [1.0, 1.0, 7 / 11.0]
    end
  end

  context "with the whole of No. 1" do
    let(:flow) { flows.fetch(1).call }
    let(:sequences) { finder.sequences }

    # The table above, and nothing else. Bar 5 of the upper voice and bar
    # 13 of the lower hold four notes down the scale and then broken thirds,
    # which are no sequence.
    it "finds the sequences pinned above and no others" do
      found = [upper, lower].map { |voice| finder.in(voice).map { |sequence| sequence.position.to_s } }
      expect(found).to eq [
        %w[3:1:240 9:1:000 11:1:480 13:3:000 13:4:240 15:1:240 19:1:240],
        %w[3:1:480 9:1:240 11:1:240 15:3:240 19:1:480]
      ]
    end

    it "finds only models of three notes or more, stated twice or more" do
      expect(sequences.map { |sequence| [sequence.model_length >= 3, sequence.statement_count >= 2] }).to all eq [true, true]
    end

    it "finds no restatement at the unison or the octave" do
      expect(sequences.map { |sequence| sequence.step.simple_number }).not_to include(1, 8)
    end
  end
end
