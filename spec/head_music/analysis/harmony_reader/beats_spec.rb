require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::Beats do
  def flow_for(meter, upper, lower = nil, unit: "1/8")
    voices = {upper: upper, lower: lower}.compact.map { |name, line| "V:#{name}\n#{line}\n" }.join
    HeadMusic::Notation::ABC.parse("X:1\nM:#{meter}\nL:#{unit}\nK:C\n#{voices}")
  end

  def positions(beats)
    beats.map { |beat| beat.position.to_s }
  end

  def pitches(notes)
    notes.map { |note| note.pitch.to_s }
  end

  def sounding(beats)
    beats.map { |beat| pitches(beats.notes_in(beat)).join(" ") }
  end

  describe "the beats of a meter" do
    {
      "4/4" => ["c8|]", %w[1:1:000 1:2:000 1:3:000 1:4:000], Rational(1, 4), [100, 60, 80, 60]],
      "3/4" => ["c6|]", %w[1:1:000 1:2:000 1:3:000], Rational(1, 4), [100, 60, 60]],
      "3/8" => ["c3|]", %w[1:1:000 1:2:000 1:3:000], Rational(1, 8), [100, 60, 60]],
      "6/8" => ["c6|]", %w[1:1:000 1:4:000], Rational(3, 8), [100, 80]],
      "9/8" => ["c9|]", %w[1:1:000 1:4:000 1:7:000], Rational(3, 8), [100, 80, 80]],
      "2/2" => ["c8|]", %w[1:1:000 1:2:000], Rational(1, 2), [100, 80]]
    }.each do |meter, (line, expected_positions, length, strengths)|
      context "with a bar of #{meter}" do
        subject(:beats) { described_class.new(flow_for(meter, line)) }

        it "has #{expected_positions.length} beats" do
          expect(positions(beats)).to eq expected_positions
        end

        it "makes each #{length} of a whole note long, end to end" do
          expect(beats.map { |beat| [beat.onset, beat.length] }).to eq expected_positions.each_index.map { |index| [index * length, length] }
        end

        it "takes each beat's strength from the meter" do
          expect(beats.map(&:strength)).to eq strengths
        end
      end
    end

    it "numbers the beats through the flow, from 0" do
      beats = described_class.new(flow_for("3/4", "c6|d6|]"))
      expect(beats.map { |beat| [beat.index, beat.bar_number] }).to eq [[0, 1], [1, 1], [2, 1], [3, 2], [4, 2], [5, 2]]
    end

    it "knows where each beat ends" do
      beats = described_class.new(flow_for("6/8", "c6|d6|]"))
      expect(beats.map { |beat| beat.next_position.to_s }).to eq %w[1:4:000 2:1:000 2:4:000 3:1:000]
      expect(beats.map(&:finish)).to eq [Rational(3, 8), Rational(3, 4), Rational(9, 8), Rational(3, 2)]
    end

    it "tells the downbeat and the strong beats" do
      beats = described_class.new(flow_for("4/4", "c8|]"))
      expect([beats.map(&:downbeat?), beats.map(&:strong?)]).to eq [[true, false, false, false], [true, false, true, false]]
    end

    it "reads each bar in its own meter" do
      flow = HeadMusic::Content::Flow.new(key_signature: "C major", meter: "3/4")
      flow.change_meter(2, "6/8")
      voice = flow.add_voice
      %w[1:1 2:1].each { |position| voice.place(position, :dotted_half, "C4") }
      expect(positions(described_class.new(flow))).to eq %w[1:1:000 1:2:000 1:3:000 2:1:000 2:4:000]
    end

    it "holds frozen beats" do
      expect(described_class.new(flow_for("4/4", "c8|]")).to_a).to all be_frozen
    end
  end

  describe "where the music ends" do
    it "stops with the last beat a note sounds in" do
      beats = described_class.new(flow_for("4/4", "c8|d4|]"))
      expect(positions(beats)).to eq %w[1:1:000 1:2:000 1:3:000 1:4:000 2:1:000 2:2:000]
    end

    it "keeps a beat in which every voice rests" do
      beats = described_class.new(flow_for("4/4", "c2 z2 z2 c2|]", "z8|]"))
      expect(sounding(beats)).to eq ["C5", "", "", "C5"]
    end

    it "has no beats where nothing sounds" do
      beats = described_class.new(HeadMusic::Content::Flow.new)
      expect([beats.to_a, beats.empty?, beats.at("1:1")]).to eq [[], true, nil]
    end
  end

  describe "a pickup bar" do
    def pickup_flow(position, duration)
      flow = HeadMusic::Content::Flow.new(key_signature: "C major", meter: "3/4")
      voice = flow.add_voice
      voice.place(position, duration, "G4")
      voice.place("1:1", :dotted_half, "C5")
      flow
    end

    it "holds the one beat a pickup of a beat falls in" do
      beats = described_class.new(pickup_flow("0:3", :quarter))
      expect(positions(beats)).to eq %w[0:3:000 1:1:000 1:2:000 1:3:000]
      expect(beats.map(&:onset)).to eq [0, Rational(1, 4), Rational(1, 2), Rational(3, 4)]
    end

    it "holds the whole beat a shorter pickup falls in, begun before the first sound" do
      beats = described_class.new(pickup_flow("0:3:480", :eighth))
      expect(positions(beats)).to eq %w[0:3:000 1:1:000 1:2:000 1:3:000]
      expect([beats.first.onset, beats.first.finish, beats.first.strength]).to eq [Rational(-1, 8), Rational(1, 8), 60]
    end

    it "holds every beat a longer pickup falls in" do
      beats = described_class.new(pickup_flow("0:2", :half))
      expect(positions(beats)).to eq %w[0:2:000 0:3:000 1:1:000 1:2:000 1:3:000]
    end

    it "sounds the pickup in its beat" do
      beats = described_class.new(pickup_flow("0:3:480", :eighth))
      expect(sounding(beats)).to eq %w[G4 C5 C5 C5]
    end

    it "reads the pickup of Bach's Invention No. 3 as one beat of 3/8" do
      flow = HeadMusic::Notation::Kern.parse(File.read("spec/fixtures/notation/kern/bach_invention_03.krn"))
      expect(positions(described_class.new(flow)).first(4)).to eq %w[0:3:000 1:1:000 1:2:000 1:3:000]
    end
  end

  describe "the notes sounding in a beat" do
    subject(:beats) { described_class.new(flow) }

    let(:flow) { flow_for("4/4", "c d/ e/ f4 g2|]", "C4 z G,/ A,/ B,2|]") }
    let(:upper) { flow.voices.first }
    let(:lower) { flow.voices.last }

    it "lists each voice's notes in the flow's order, and each voice's as they begin" do
      expect(sounding(beats)).to eq ["C5 D5 E5 C4", "F5 C4", "F5 G3 A3", "G5 B3"]
    end

    it "sounds a note in every beat it overlaps" do
      held = upper.notes[3]
      expect(beats.select { |beat| beats.notes_in(beat).include?(held) }.map(&:index)).to eq [1, 2]
    end

    it "leaves out a note that ends as the beat begins" do
      expect(pitches(beats.notes_in(beats[2]))).not_to include "C4"
    end

    it "answers the flow's own notes" do
      expect(beats.notes_in(beats[0])).to eq [*upper.notes.first(3), lower.notes.first]
    end

    it "answers one voice's notes in a beat" do
      expect([pitches(beats.notes_of(upper, beats[2])), pitches(beats.notes_of(lower, beats[2]))]).to eq [%w[F5], %w[G3 A3]]
    end

    it "knows where each note begins and ends" do
      expect(upper.notes.map { |note| [beats.onset_of(note), beats.finish_of(note)] })
        .to eq [[0, Rational(1, 8)], [Rational(1, 8), Rational(3, 16)], [Rational(3, 16), Rational(1, 4)], [Rational(1, 4), Rational(3, 4)], [Rational(3, 4), 1]]
    end

    it "lists every note that sounds" do
      expect(beats.notes).to match_array upper.notes + lower.notes
    end

    it "sounds only the voices it is narrowed to, in the flow's beats" do
      narrowed = described_class.new(flow, voices: [lower])
      expect([sounding(narrowed), narrowed.notes]).to eq [["C4", "C4", "G3 A3", "B3"], lower.notes]
    end

    it "lists a chord's note once" do
      chords = described_class.new(flow_for("4/4", "[ceg]8|]"))
      expect(chords.map { |beat| chords.notes_in(beat).length }).to eq [1, 1, 1, 1]
    end
  end

  describe "#at" do
    subject(:beats) { described_class.new(flow_for("6/8", "c6|d6|]")) }

    it "finds the beat that begins at a position" do
      expect(beats.at("1:4")).to eq beats[1]
    end

    it "finds the beat a position falls inside" do
      expect([beats.at("1:3"), beats.at("2:6:100")]).to eq [beats[0], beats[3]]
    end

    it "takes a position of the flow" do
      expect(beats.at(beats.flow.position(2, 1, 0))).to eq beats[2]
    end

    it "finds nothing before the first beat or after the last" do
      expect([beats.at("0:6"), beats.at("3:1")]).to eq [nil, nil]
    end
  end
end
