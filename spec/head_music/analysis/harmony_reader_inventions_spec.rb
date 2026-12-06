require "spec_helper"

# The reader on Bach's fifteen two-part inventions, whole. No. 1 is
# music_xml/bach_invention_01.head_music.musicxml and the rest are
# kern/bach_invention_NN.krn.
#
# The counts pin how much the reader names, not whether it is right: no
# analysis of the inventions is compared here. What is known is read in the
# score: No. 1 opens on I for a bar and V for a bar, and the last beat of
# bar 8 is the dominant seventh of G, C5 over D4. No. 6 opens on a chain of
# suspensions in the upper voice over a rising bass.
describe HeadMusic::Analysis::HarmonyReader do
  fixtures = File.expand_path("../../fixtures/notation", __dir__)

  def self.invention(fixtures, number)
    return HeadMusic::Notation::MusicXML.parse(File.read(File.join(fixtures, "music_xml", "bach_invention_01.head_music.musicxml"))) if number == 1

    HeadMusic::Notation::Kern.parse(File.read(File.join(fixtures, "kern", format("bach_invention_%02d.krn", number))))
  end

  # [beats, named, ambiguous, silent]
  {
    1 => [88, 67, 21, 0], 2 => [108, 61, 47, 0], 3 => [178, 121, 57, 0], 4 => [156, 115, 41, 0], 5 => [128, 89, 39, 0],
    6 => [186, 157, 29, 0], 7 => [92, 77, 15, 0], 8 => [100, 83, 17, 0], 9 => [102, 70, 32, 0], 10 => [96, 89, 7, 0],
    11 => [92, 72, 20, 0], 12 => [84, 65, 19, 0], 13 => [100, 74, 26, 0], 14 => [80, 70, 10, 0], 15 => [88, 61, 27, 0]
  }.each do |number, (beats, named, ambiguous, silent)|
    it "names #{named} of the #{beats} beats of No. #{number} and leaves #{ambiguous} ambiguous" do
      harmonies = described_class.new(self.class.invention(fixtures, number)).harmonies
      expect([harmonies.length, harmonies.count(&:named?), harmonies.count(&:ambiguous?), harmonies.count(&:silent?)]).to eq [beats, named, ambiguous, silent]
    end
  end

  context "with No. 6" do
    let(:reader) { described_class.new(self.class.invention(fixtures, 6)) }

    it "reads the triads under the suspensions of bar 2, and no seventh chord made of them" do
      harmonies = reader.harmonies.select { |harmony| harmony.position.bar_number == 2 }
      expect(harmonies.map(&:to_s)).to eq ["IV in E major", "V in E major", "IV6 in E major"]
    end

    it "takes each suspended note of bar 2 for no chord tone, and its resolution for one" do
      tones = reader.harmonies.select { |harmony| harmony.position.bar_number == 2 }.map do |harmony|
        harmony.notes.select { |note| note.voice.equal?(reader.flow.voices.first) }.map { |note| harmony.chord_tone?(note) }
      end
      expect(tones).to eq [[false, true], [false, true], [false, true]]
    end
  end

  context "with No. 12" do
    let(:reader) { described_class.new(self.class.invention(fixtures, 12)) }

    it "holds the dominant seventh of IV through the first half of bar 16, G natural a chord tone" do
      harmonies = reader.harmonies.select { |harmony| harmony.position.bar_number == 16 }.first(2)
      naturals = harmonies.last.notes.select { |note| note.pitch.to_s == "G4" }
      expect([harmonies.map(&:to_s), naturals.map { |note| harmonies.last.chord_tone?(note) }]).to eq [["V7/IV in A major", "V7/IV in A major"], [true, true]]
    end
  end

  context "with No. 1" do
    let(:reader) { described_class.new(self.class.invention(fixtures, 1)) }

    def bar(number)
      reader.harmonies.select { |harmony| harmony.position.bar_number == number }.map(&:to_s)
    end

    it "reads I through bar 1, and leaves its last beat ambiguous, the lower voice's F leading with vii°64" do
      expect(bar(1)).to eq ["I in C major", "I in C major", "I in C major", "ambiguous: vii°64 or I6 in C major"]
    end

    it "reads V through bar 2, with the seventh on its last beat" do
      expect(bar(2)).to eq ["V in C major", "V in C major", "V in C major", "V65 in C major"]
    end

    it "reads the dominant of G through bar 8" do
      expect(bar(8)).to eq ["V64 in G major", "V6 in G major", "V64 in G major", "V42 in G major"]
    end

    it "takes C5 over D4 on the last beat of bar 8 for chord tones, and the B4 between for none" do
      harmony = reader.at("8:4")
      tones = harmony.notes.to_h { |note| [note.pitch.to_s, harmony.chord_tone?(note)] }
      expect(tones).to eq("D5" => true, "B4" => false, "C5" => true, "A4" => true, "C4" => true, "D4" => true)
    end
  end
end
