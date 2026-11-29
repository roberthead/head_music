require "spec_helper"

# The openings of four of Bach's two-part inventions, from the
# Bach-Gesellschaft text.
#
# No. 1, BWV 772, whole: music_xml/bach_invention_01.head_music.musicxml, the
# gem's render of lily_pond/bach_invention_01.ly.
#
# Nos. 4 (BWV 775, bars 1-17), 8 (BWV 779, bars 1-9), and 10 (BWV 781, bars
# 1-8): kern/bach_invention_NN_opening.krn, transcribed from the Mutopia
# Project's LilyPond sources (Allen Garvin, public domain) and written by the
# gem's kern writer. Notes and rests only: the ornaments are left out, and the
# left hand of No. 8 stays in the bass clef through bars 4-7. Every note's
# position, pitch, and duration agrees with the Humdrum encodings.
describe HeadMusic::Analysis::ImitationFinder do
  fixtures = File.expand_path("../../fixtures/notation", __dir__)

  def self.kern_flow(fixtures, number)
    -> { HeadMusic::Notation::Kern.parse(File.read(File.join(fixtures, "kern", "bach_invention_#{number}_opening.krn"))) }
  end

  let(:finder) { described_class.new(flow) }
  let(:imitations) { finder.imitations }
  let(:first_voice) { flow.voices.min_by { |voice| voice.notes.first.position } }
  let(:second_voice) { (flow.voices - [first_voice]).first }

  def facts(imitation)
    {
      leader: imitation.leader.equal?(first_voice) ? :first : :second,
      leader_span: [imitation.leader_position, imitation.leader_end_position].map(&:to_s),
      follower_span: [imitation.follower_position, imitation.follower_end_position].map(&:to_s),
      length: imitation.length,
      delay: imitation.delay,
      delay_in_bars: imitation.delay_in_bars,
      transposition: [imitation.transposition.name, imitation.transposition_direction],
      changes: imitation.changes,
      shares: [imitation.interval_match, imitation.duration_match],
      kind: imitation.kind
    }
  end

  def pitches_of(notes)
    notes.map { |note| note.pitch.to_s }
  end

  {
    "No. 1 in C major, answered after half a bar at the octave" => {
      flow: -> { HeadMusic::Notation::MusicXML.parse(File.read(File.join(fixtures, "music_xml", "bach_invention_01.head_music.musicxml"))) },
      note_counts: [238, 217],
      facts: {
        leader: :first, leader_span: %w[1:1:240 1:3:480], follower_span: %w[1:3:240 2:1:480], length: 8,
        delay: Rational(1, 2), delay_in_bars: Rational(1, 2), transposition: ["perfect octave", :descending],
        changes: [], shares: [1.0, 1.0], kind: :real
      },
      leader_pitches: %w[C4 D4 E4 F4 D4 E4 C4 G4]
    },
    "No. 4 in D minor, answered after two bars at the octave" => {
      flow: kern_flow(fixtures, "04"),
      note_counts: [81, 70],
      facts: {
        leader: :first, leader_span: %w[1:1:000 4:1:000], follower_span: %w[3:1:000 6:1:000], length: 15,
        delay: Rational(3, 4), delay_in_bars: 2, transposition: ["perfect octave", :descending],
        changes: [], shares: [1.0, 1.0], kind: :real
      },
      leader_pitches: %w[D4 E4 F4 G4 A4 B♭4 C♯4 B♭4 A4 G4 F4 E4 F4 A4 D5]
    },
    "No. 8 in F major, a canon at the octave after one bar" => {
      flow: kern_flow(fixtures, "08"),
      note_counts: [87, 76],
      facts: {
        leader: :first, leader_span: %w[1:1:480 7:2:000], follower_span: %w[2:1:480 8:2:000], length: 60,
        delay: Rational(3, 4), delay_in_bars: 1, transposition: ["perfect octave", :descending],
        changes: [], shares: [1.0, 1.0], kind: :real
      },
      leader_pitches: %w[F4 A4 F4 C5 F4 F5 E5 D5]
    },
    "No. 10 in G major, answered after one bar a fourth below" => {
      flow: kern_flow(fixtures, "10"),
      note_counts: [71, 56],
      facts: {
        leader: :first, leader_span: %w[1:1:000 3:2:000], follower_span: %w[2:1:000 4:2:000], length: 18,
        delay: Rational(9, 8), delay_in_bars: 1, transposition: ["perfect eleventh", :descending],
        changes: [], shares: [16 / 17.0, 1.0], kind: :tonal
      },
      leader_pitches: %w[G4 B4 D5 B4 G4 D5 B4 G4 G5 F♯5 D5 A5 F♯5 D5 A5 F♯5 D5 G5]
    }
  }.each do |title, expected|
    context "with #{title}" do
      let(:flow) { expected[:flow].call }

      it "reads both voices" do
        expect([first_voice, second_voice].map { |voice| voice.notes.length }).to eq expected[:note_counts]
      end

      it "finds the subject and its answer first" do
        expect(facts(imitations.first)).to eq expected[:facts]
      end

      it "holds the subject's notes" do
        expect(pitches_of(imitations.first.leader_notes).first(expected[:leader_pitches].length)).to eq expected[:leader_pitches]
      end
    end
  end

  context "with the whole of No. 1" do
    let(:flow) { HeadMusic::Notation::MusicXML.parse(File.read(File.join(fixtures, "music_xml", "bach_invention_01.head_music.musicxml"))) }
    let(:entries) { imitations.first(4).map { |imitation| facts(imitation) } }

    let(:entry_places) do
      [
        [:first, %w[1:1:240 1:3:480], %w[1:3:240 2:1:480], Rational(1, 2)],
        [:second, %w[1:3:240 2:1:480], %w[2:1:240 2:3:480], Rational(1, 2)],
        [:first, %w[2:1:240 2:3:000], %w[2:3:240 3:1:000], Rational(1, 2)],
        [:second, %w[2:3:240 3:1:000], %w[3:1:240 3:3:000], Rational(1, 2)]
      ]
    end
    let(:entry_shapes) do
      [
        [8, ["perfect octave", :descending], [], :real],
        [8, ["perfect twelfth", :ascending], [], :real],
        [7, ["perfect octave", :descending], [], :real],
        [7, ["major sixteenth", :ascending], [:inversion], :free]
      ]
    end

    it "finds the four entries of bars 1 to 3, each half a bar after the last" do
      expect(entries.map { |entry| entry.values_at(:leader, :leader_span, :follower_span, :delay) }).to eq entry_places
    end

    it "finds the answer at the octave, the subject at the twelfth, and bar 3 upside down" do
      expect(entries.map { |entry| entry.values_at(:length, :transposition, :changes, :kind) }).to eq entry_shapes
    end

    it "keeps more candidates than imitations" do
      expect(finder.candidates.length).to be > imitations.length
    end

    it "draws every imitation from the candidates" do
      expect(finder.candidates).to include(*imitations)
    end
  end

  context "with the opening of No. 4" do
    let(:flow) { self.class.kern_flow(fixtures, "04").call }

    it "finds the upper voice answering the lower in turn" do
      expect(facts(imitations[1])).to include(
        leader: :second, leader_span: %w[3:1:000 5:2:000], follower_span: %w[5:1:000 7:1:240], length: 13,
        delay_in_bars: 2, transposition: ["perfect fifteenth", :ascending], kind: :real
      )
    end
  end

  context "with the opening of No. 10" do
    let(:flow) { self.class.kern_flow(fixtures, "10").call }
    let(:answer) { imitations.first }

    it "finds the answer at the fourth, counted as a simple interval" do
      expect(answer.transposition.simple_number).to eq 4
    end

    it "holds the answer's notes, changed at the leap after the eighth note" do
      expect(pitches_of(answer.follower_notes)).to eq %w[D3 F♯3 A3 F♯3 D3 A3 F♯3 D3 C4 B3 G3 D4 B3 G3 D4 B3 G3 C4]
    end
  end
end
