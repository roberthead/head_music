require "spec_helper"
require "digest"

# Bach's two-part inventions, whole, in kern/bach_invention_NN.krn.
#
# Nos. 2, 3, 4, 5, 7, 8, 10, 11, 13, 14, and 15 come from the Mutopia
# Project's LilyPond sources (Allen Garvin, Public Domain), typeset from the
# Bach-Gesellschaft edition. LilyPond listed each source's notes, rests, and
# ties, and the gem's kern writer wrote the fixture from that list.
#
# Left out: grace notes, ornaments, slurs, articulations, fermatas, clef
# changes, and tempo. A tied chain is one note, as the gem holds it. The
# closing chord of No. 8 is whole.
#
# Each fixture was checked note for note (position, spelled pitch, length)
# against the Humdrum encoding (David Huron, 1994), which stays out of the
# repository, and every difference was read in the Bach-Gesellschaft score.
# Three notes follow the score against the Mutopia source: No. 5, bar 17,
# lower voice, fourth sixteenth, D♭4 (source B♭3); No. 7, bar 16, upper
# voice, thirteenth sixteenth, D♯5 (source D5); No. 13, bar 15, upper voice,
# A♭5 (source A5). Where the fixture differs from Humdrum it follows the
# score: a tie in No. 2, bar 6; accidentals that hold through the bar in
# Nos. 5 (bar 14), 7 (bar 2), 11 (bars 12 and 19), and 15 (bar 17); a full
# last bar in No. 3; and the appoggiaturas of No. 3, bar 4, and No. 5,
# bar 32, which Humdrum writes out and the fixture leaves out as grace notes.
# No. 5, bar 32 keeps the source's three thirty-seconds as a triplet.
#
# Nos. 6, 9, and 12 were transcribed by hand from the Bach-Gesellschaft
# edition itself (Band 3, 1853, pp. 7-8, 11, and 14-15, in the scan at
# archive.org/details/bach-gesellschaft-ausgabe), since their Mutopia sources
# are not in the public domain. Each was then checked against the Humdrum
# encoding and the Mutopia text, and every difference read again in the scan.
# No. 9 keeps the score's A natural in bar 21 of the upper voice, where
# Humdrum has A flat.
describe HeadMusic::Notation::Kern do
  # number => key, meter, notes and last note position in the upper voice,
  # the same for the lower voice, and the start of the SHA-256 of the text.
  # The checks above were made once, by hand; the digest is what holds a
  # fixture to them, since a changed pitch moves none of the counts.
  inventions = {
    "02" => ["C minor", "4/4", 328, "27:1:000", 306, "27:1:000", "b49ac1f3f37b"],
    "03" => ["D major", "3/8", 246, "59:1:000", 248, "59:1:000", "dcea00e53602"],
    "04" => ["D minor", "3/8", 243, "52:1:000", 200, "52:1:000", "f95fcf75a19f"],
    "05" => ["E♭ major", "4/4", 351, "32:3:000", 382, "32:3:000", "70c6ff41c2aa"],
    "06" => ["E major", "3/8", 304, "62:2:240", 243, "62:3:000", "11988ef94a2f"],
    "07" => ["E minor", "4/4", 242, "23:3:000", 231, "23:3:000", "fe03caba044f"],
    "08" => ["F major", "3/4", 295, "34:1:000", 301, "34:1:000", "09b7f13e402a"],
    "09" => ["F minor", "3/4", 255, "34:1:000", 303, "34:1:000", "7d07b106ccc1"],
    "10" => ["G major", "9/8", 226, "32:4:000", 213, "32:7:000", "334a0bac33c9"],
    "11" => ["G minor", "4/4", 288, "23:3:000", 280, "23:3:000", "d0011c223785"],
    "12" => ["A major", "12/8", 358, "21:10:000", 327, "21:10:000", "8be10dcd3495"],
    "13" => ["A minor", "4/4", 301, "25:4:000", 263, "25:3:000", "9d11375336f2"],
    "14" => ["B♭ major", "4/4", 295, "20:1:000", 297, "20:1:000", "adfe3792ca16"],
    "15" => ["B minor", "4/4", 262, "22:1:000", 215, "22:1:000", "37df9f3873cc"]
  }

  fixture = ->(name) { File.read(File.expand_path("../../fixtures/notation/kern/bach_invention_#{name}.krn", __dir__)) }

  inventions.each do |number, (key, meter, upper_count, upper_last, lower_count, lower_last, digest)|
    context "with Invention #{number.to_i}" do
      subject(:flow) { described_class.parse(fixture.call(number)) }

      it "reads two voices, upper then lower" do
        upper, lower = flow.voices
        expect([flow.voices.length, upper.notes.first.pitch > lower.notes.first.pitch]).to eq [2, true]
      end

      it "reads the key and the meter" do
        expect([flow.key_signature.name, flow.meter.to_s]).to eq [key, meter]
      end

      it "reads every note of both voices" do
        expect(flow.voices.map { |voice| voice.notes.length }).to eq [upper_count, lower_count]
      end

      it "ends each voice where the piece ends" do
        expect(flow.voices.map { |voice| voice.notes.last.position.to_s }).to eq [upper_last, lower_last]
      end

      it "is the text that was checked against the score" do
        expect(Digest::SHA256.hexdigest(fixture.call(number))[0, 12]).to eq digest
      end

      it "is what the kern writer writes" do
        expect(flow.to_kern).to eq fixture.call(number)
      end
    end
  end

  it "reads the pickup of Invention 3 as bar 0" do
    flow = described_class.parse(fixture.call("03"))
    expect(flow.voices.map { |voice| voice.notes.first.position.to_s }).to eq ["0:3:000", "2:3:000"]
  end

  # bars of the whole piece that each earlier excerpt holds, numbered from 1
  # in the excerpt
  excerpts = {
    "04_opening" => ["04", 1..17],
    "04_close" => ["04", 49..52],
    "08_opening" => ["08", 1..9],
    "08_close" => ["08", 32..34],
    "10_opening" => ["10", 1..8],
    "10_close" => ["10", 30..32]
  }

  def notes_within(flow, bars)
    flow.voices.map do |voice|
      voice.notes.select { |note| bars.cover?(note.position.bar_number) }.map do |note|
        [note.position.bar_number - bars.first, note.position.to_s.split(":", 2).last, note.pitches.map(&:to_s), note.rhythmic_duration.to_s]
      end
    end
  end

  excerpts.each do |name, (number, bars)|
    it "holds the excerpt #{name} in bars #{bars.first}-#{bars.last} of Invention #{number.to_i}" do
      excerpt = described_class.parse(fixture.call(name))
      whole = described_class.parse(fixture.call(number))
      expect(notes_within(whole, bars)).to eq notes_within(excerpt, 1..bars.size)
    end
  end
end
