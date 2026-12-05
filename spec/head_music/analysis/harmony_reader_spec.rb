require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader do
  def flow_for(upper, lower = nil, key: "C", meter: "4/4", unit: "1/4")
    voices = {upper: upper, lower: lower}.compact.map { |name, line| "V:#{name}\n#{line}\n" }.join
    HeadMusic::Notation::ABC.parse("X:1\nM:#{meter}\nL:#{unit}\nK:#{key}\n#{voices}")
  end

  def read(*lines, **options)
    described_class.new(flow_for(*lines, **options)).harmonies
  end

  # Each beat's numeral, marked ? when it is ambiguous; a silent beat's "silent".
  def numerals(harmonies)
    harmonies.map { |harmony| harmony.chord ? "#{harmony.chord.numeral}#{"?" if harmony.ambiguous?}" : harmony.to_s }
  end

  def pitches(notes)
    notes.map { |note| note.pitch.to_s }
  end

  subject(:reader) { described_class.new(flow) }

  let(:flow) { flow_for("c e g e|d z f d|e4|]", "C4|G,4|C4|]") }

  describe "the home key" do
    it "is the key the signature is written for" do
      expect(reader.home.name).to eq "C major"
    end

    it "is minor for a minor signature" do
      expect(described_class.new(flow_for("a4|]", "A,4|]", key: "Am")).home.name).to eq "A minor"
    end

    it "is the major or minor key on a mode's tonic, by its third" do
      expect(described_class.new(flow_for("d4|]", "D4|]", key: "Ddor")).home.name).to eq "D minor"
    end

    it "is the key it is given" do
      home = HeadMusic::Rudiment::Key.get("G major")
      expect(described_class.new(flow, home: home).home).to equal home
    end

    it "is the key it is given by name" do
      expect(described_class.new(flow, home: "G major").home).to equal HeadMusic::Rudiment::Key.get("G major")
    end

    it "must be a major or minor key, and is refused before anything is read" do
      ["Q major", "G dorian", 3, HeadMusic::Rudiment::KeySignature.get("G major")].each do |home|
        expect { described_class.new(flow, home: home) }.to raise_error ArgumentError
      end
      expect { described_class.new(flow, home: "Q major") }.to raise_error ArgumentError, /home: must be a major or minor Key or its name, not "Q major"/
    end
  end

  it "reads a flow and nothing else" do
    expect { described_class.new(flow.voices.first) }.to raise_error ArgumentError, /expected a Flow/
  end

  describe "#harmonies" do
    it "answers one implied harmony for each beat, in order" do
      expect(reader.harmonies).to all be_a HeadMusic::Analysis::ImpliedHarmony
      expect(reader.harmonies.map { |harmony| harmony.position.to_s })
        .to eq %w[1:1:000 1:2:000 1:3:000 1:4:000 2:1:000 2:2:000 2:3:000 2:4:000 3:1:000 3:2:000 3:3:000 3:4:000]
    end

    it "gives each the notes sounding in its beat" do
      expect(reader.harmonies.first(6).map { |harmony| harmony.notes.map { |note| note.pitch.to_s } })
        .to eq [%w[C5 C4], %w[E5 C4], %w[G5 C4], %w[E5 C4], %w[D5 G3], %w[G3]]
    end

    it "answers the same harmonies each time" do
      expect(reader.harmonies).to equal reader.harmonies
    end

    it "is empty for a flow in which nothing sounds" do
      expect(described_class.new(HeadMusic::Content::Flow.new).harmonies).to eq []
    end
  end

  describe "#at" do
    it "answers the harmony of the beat a position falls in" do
      expect([reader.at("2:1"), reader.at("2:3:480"), reader.at(flow.position(3, 4, 0))])
        .to eq [reader.harmonies[4], reader.harmonies[6], reader.harmonies[11]]
    end

    it "answers nothing outside the music" do
      expect([reader.at("0:4"), reader.at("4:1")]).to eq [nil, nil]
    end

    it "answers the chord read there" do
      expect([reader.at("1:2"), reader.at("2:3:240"), reader.at("3:4")].map(&:to_s)).to eq ["I in C major", "V7 in C major", "I in C major"]
    end
  end

  describe "#around" do
    let(:harmonies) { reader.harmonies }

    it "answers a harmony with the harmonies of the beats on either side, in order" do
      expect(reader.around(harmonies[5])).to eq harmonies[4..6]
    end

    it "reaches as many beats as it is asked to" do
      expect(reader.around(harmonies[5], 3)).to eq harmonies[2..8]
    end

    it "stops at the first beat and at the last" do
      expect([reader.around(harmonies.first), reader.around(harmonies.last, 2)]).to eq [harmonies[0..1], harmonies[-3..]]
    end

    it "answers a silent beat as its harmony" do
      silent = described_class.new(flow_for("c2 z2|e4|]", "C2 z2|C4|]"))
      expect(silent.around(silent.harmonies[1]).map(&:silent?)).to eq [false, false, true]
    end
  end

  describe "the chord of each beat" do
    it "is named by its degree in the key" do
      expect(numerals(read("c e g e|d B G B|c4|]", "C4|G,4|C4|]"))).to eq %w[I I I I V V V V I I I I]
    end

    context "when the key changes" do
      let(:flow) do
        flow_for(
          "c e g c'|f e d c|d ^f g b|a g ^f d|g b d ^f|g d ^f g|g d ^f2|g2 d2|e f g e|f d B d|c4|]",
          "C2 E2|F,2 G,2|G,2 B,2|D2 D2|G,2 B,2|G,2 D2|G,2 ^F,2|G,2 B,2|C2 C2|F,2 G,2|C4|]"
        )
      end

      it "is named in the key region of its bar" do
        expect(%w[2:3 3:1 4:3 9:1].map { |position| reader.at(position).to_s }).to eq ["V in C major", "I in G major", "V in G major", "I in C major"]
      end
    end

    it "holds the rival and the margin it is led by" do
      harmony = read("c e g e|d B G B|c4|]", "C4|G,4|C4|]").first
      expect(harmony).to have_attributes(named?: true, ambiguous?: false, rival: be_a(HeadMusic::Analysis::RomanNumeral), margin: be > 0.2)
    end

    it "tells its chord tones from the notes foreign to it" do
      harmony = read("d3/2g/4f/4 e2|]", "G,2 C2|]")[1]
      expect([pitches(harmony.notes), pitches(harmony.chord_tones)]).to eq [%w[D5 G5 F5 G3], %w[D5 G5 G3]]
    end

    it "is the same however often the flow is read" do
      expect(described_class.new(flow).harmonies).to eq reader.harmonies
    end

    it "is frozen with the rest" do
      expect(reader.harmonies).to be_frozen
    end
  end

  describe "a seventh chord" do
    it "is read where its seventh sounds, and not before" do
      expect(numerals(read("d2 f2|e4|]", "G,2 G,2|C4|]"))).to eq %w[V V V7 V7 I I I I]
    end

    it "takes more of its seventh than a passing sixteenth" do
      expect(numerals(read("d3/2g/4f/4 e2|]", "G,2 C2|]"))).to eq %w[V V I I]
    end

    it "is read from a seventh that passes in half the beat" do
      expect(numerals(read("dg/f/ e2|]", "G,2 C2|]", meter: "2/4"))).to eq %w[V V7 I I]
    end

    it "is no rival of the triad it holds, so V against V7 is not ambiguity" do
      harmony = read("dg/f/ e2|]", "G,2 C2|]", meter: "2/4")[1]
      expect(harmony).to have_attributes(named?: true, rival: have_attributes(degree: be_between(1, 4).or(be > 5)))
    end
  end

  describe "the bass" do
    it "favors the chord whose root the lower voice sounds" do
      expect(numerals(read("z4|d4|]", "E4|G,4|]")).first(4)).to eq %w[iii iii iii iii]
    end

    it "doubts the triad whose fifth it sounds: E over G is not named the six-four" do
      expect(numerals(read("c2 e2|d4|c4|]", "C2 G,2|G,4|C4|]")).first(4)).to eq %w[I I iii6? iii6?]
    end

    it "is the lower voice's only: the same note alone in the upper voice is no root" do
      expect(numerals(read("e4|d4|]", "z4|G,4|]")).first(4)).to eq %w[I I I I]
    end

    it "gives the chord its inversion" do
      expect(numerals(read("c2 c2|c2 d2|e4|]", "E2 G2|F2 G,2|C4|]"))).to eq %w[I6 I6 I64 I64 IV IV V V I I I I]
    end

    it "gives a seventh chord its inversion" do
      expect(numerals(read("g2 g2|g2 d2|e4|]", "B,2 D2|F2 F2|E4|]")).first(6)).to eq %w[V6 V6 V64 V64 V42 V42]
    end

    it "is held while the lower voice rests and the root stays" do
      expect(numerals(read("c2 e2|d4|]", "E2 z2|G,4|]")).first(4)).to eq %w[I6 I6 I6 I6]
    end

    it "is not held through a beat in which nothing sounds: a rest ends the line" do
      expect(numerals(read("c4|z4|c e g e|]", "E4|z4|z4|]"))).to eq %w[I6 I6 I6 I6 silent silent silent silent I I I I]
    end

    it "is the root when the lower voice has not sounded: the upper voice gives no inversion" do
      expect(read("e4|d4|]", "z4|G,4|]").first(4).map { |harmony| harmony.chord.inversion }).to eq [0, 0, 0, 0]
    end
  end

  describe "the beats of a compound or a short meter" do
    it "reads two chords in a bar of 6/8" do
      expect(numerals(read("c e g f a c'|]", "C3 F,3|]", meter: "6/8", unit: "1/8"))).to eq %w[I IV]
    end

    it "reads three chords in a bar of 9/8" do
      expect(numerals(read("c e g f a c' g b d'|]", "C3 F,3 G,3|]", meter: "9/8", unit: "1/8"))).to eq %w[I IV V]
    end

    it "reads three chords in a bar of 3/8" do
      expect(numerals(read("e f d|e3|]", "C F, G,|C3|]", meter: "3/8", unit: "1/8"))).to eq %w[I IV V I I I]
    end
  end

  describe "a beat in which every voice rests" do
    let(:harmonies) { read("c2 z2|e4|]", "C2 z2|C4|]") }

    it "is silent, with no chord" do
      expect(harmonies[2]).to have_attributes(silent?: true, named?: false, ambiguous?: false, chord: nil, rival: nil, margin: nil, notes: [])
    end

    it "leaves the beats around it read" do
      expect(numerals(harmonies)).to eq %w[I I silent silent I I I I]
    end
  end

  describe "two chords too close to call" do
    let(:harmonies) { read("e2 g2|]") }

    it "are ambiguous: G alone after E is the root of V or the fifth of I" do
      expect(harmonies[2]).to have_attributes(ambiguous?: true, named?: false, margin: be < 0.15)
    end

    it "are both held, the leader as the chord and the other as its rival" do
      expect([harmonies[2].chord.numeral, harmonies[2].rival.numeral, harmonies[2].to_s]).to eq ["V", "I", "ambiguous: V or I in C major"]
    end

    it "leave the beats that are clear named" do
      expect(numerals(harmonies)).to eq %w[I I V? V?]
    end
  end

  describe "an applied chord" do
    it "is named by the degree it is the dominant of: D7 before G in C major is V7/V" do
      harmony = read("e2 e2 ^fc' ac'|b2 d'2 b4|c'8|]", "C4 D4|G,4 G,4|C8|]", unit: "1/8")[2]
      expect(harmony.chord).to have_attributes(numeral: "V7/V", applied?: true, applied_to: "V", degree: 5)
      expect([harmony.to_s, harmony.chord.root_spelling.to_s, pitches(harmony.chord_tones)]).to eq ["V7/V in C major", "D", %w[F♯5 C6 D4]]
    end

    it "is named by a minor degree in lower case: A7 before D minor in C major is V7/ii" do
      harmonies = read("e2 e2 ^cg eg|f2 a2 d2 B2|c8|]", "C4 A,4|D4 G,4|C8|]", unit: "1/8")
      expect([harmonies[2].to_s, harmonies[4].to_s]).to eq ["V7/ii in C major", "ii in C major"]
    end

    it "is read from its chromatic note: F sharp over D is V of V, and A over D is ii" do
      expect([read("e2 ^f2|g4|]", "C2 D2|G,4|]")[2].to_s, read("e2 a2|g4|]", "C2 D2|G,4|]")[2].to_s]).to eq ["V/V in C major", "ii in C major"]
    end

    it "is no rival in a beat of the key's own notes: E over A is vi, with no V of ii beside it" do
      harmony = read("c2 e2|d4|]", "C2 A,2|G,4|]")[2]
      expect(harmony).to have_attributes(to_s: "vi in C major", rival: have_attributes(applied?: false))
    end
  end

  describe "a diminished seventh chord" do
    def seventh(upper, bass, resolution, key: "C")
      read("#{upper} #{upper}|#{resolution}|]", "#{bass}8|#{resolution.upcase}|]", key: key, unit: "1/8")[1]
    end

    it "is rooted where its notes are spelled, whichever is in the bass: B D F A flat in C major" do
      inversions = [["d f _a f", "B,"], ["B f _a f", "D"], ["B d _a d", "F"], ["B d f d", "_A,"]]
      expect(inversions.map { |upper, bass| seventh(upper, bass, "c8").chord.numeral }).to eq %w[vii°7 vii°65 vii°43 vii°42]
    end

    it "is no applied chord on its bass note: A flat is not G sharp" do
      expect(seventh("B d f d", "_A,", "c8")).to have_attributes(named?: true, to_s: "vii°42 in C major")
    end

    it "is applied when its notes are spelled so: G sharp B D F in C major is of vi" do
      expect(seventh("B d f d", "^G,", "a8").to_s).to eq "vii°7/vi in C major"
    end

    it "is the key's own on the raised leading tone of a minor key" do
      inversions = [["B d f d", "^G,"], ["^G B d B", "F"]]
      expect(inversions.map { |upper, bass| seventh(upper, bass, "a8", key: "Am").to_s }).to eq ["vii°7 in A minor", "vii°42 in A minor"]
    end

    it "is never of III in A minor for standing on B, though ii° is then read under it" do
      harmony = seventh("^G d f d", "B,", "a8", key: "Am")
      expect([harmony.chord.numeral, harmony.chord.applied?, harmony.rival.applied?]).to eq ["ii°", false, false]
    end
  end

  describe "the dominant and the leading tone chord inside it" do
    let(:harmony) { read("e2 f2|e4|]", "C2 B,2|C4|]")[2] }

    it "are one harmony: F over B is named, not left between vii° and V7" do
      expect(harmony).to have_attributes(named?: true, to_s: "vii° in C major")
    end

    it "are no rivals of each other" do
      expect(harmony.rival.degree).not_to eq 5
    end
  end

  describe "a chord outside the vocabulary" do
    it "is not named the nearest triad: B flat over D in A minor, the Neapolitan, is not iv" do
      harmony = read("c2 _B2|^G2 A2|]", "A,2 D2|E2 A,2|]", key: "Am")[2]
      expect(harmony).to have_attributes(named?: false, ambiguous?: true, margin: be > 0.15)
    end

    it "leaves the same beat named when its note is the key's: B over D is ii°6" do
      expect(read("c2 B2|^G2 A2|]", "A,2 D2|E2 A,2|]", key: "Am")[2].to_s).to eq "ii°6 in A minor"
    end

    it "is named when the foreign note is slight" do
      expect(read("c2 d3/2_B/2|^G2 A2|]", "A,2 D2|E2 A,2|]", key: "Am")[3].to_s).to eq "iv in A minor"
    end
  end

  describe "in a minor key" do
    let(:harmonies) { read("c2 B2|c2 d2|e2 ^G2|A4|]", "A,2 ^G,2|A,2 B,2|C2 E2|A,4|]", key: "Am") }

    it "names the chords of the key" do
      expect(numerals(harmonies).each_slice(2).map(&:first)).to eq %w[i vii° i ii° III V i i]
    end

    it "roots vii° on the raised leading tone" do
      expect([harmonies[2].chord.root_spelling.to_s, harmonies[2].chord.quality]).to eq ["G♯", :diminished_triad]
    end

    it "reads V major, by the raised leading tone" do
      expect([harmonies[10].to_s, harmonies[10].chord.spellings.map(&:to_s), pitches(harmonies[10].chord_tones)]).to eq ["V in A minor", %w[E G♯ B], %w[G♯4 E4]]
    end

    it "reads VII on the subtonic, the leading tone not raised" do
      subtonic = read("e2 d2|c2 B2|A4|]", "A,2 G,2|C2 E2|A,4|]", key: "Am")
      expect(numerals(subtonic).first(8).each_slice(2).map(&:first)).to eq %w[i VII III V]
      expect([subtonic[2].chord.root_spelling.to_s, subtonic[2].chord.quality]).to eq ["G", :major_triad]
    end

    it "takes the raised sixth of the melodic minor for the third of IV, and no chord applied to VII" do
      rising = read("e f ^f ^g|a4|]", "A,4|A,4|]", key: "Am")
      expect([rising[2].chord.numeral, rising.map { |harmony| harmony.chord.applied? }.uniq]).to eq ["IV64", [false]]
    end

    it "reads a chord applied to VII where its tritone sounds: C over F sharp" do
      expect(read("c2 c2|B2 c2|]", "A,2 ^F,2|G,2 C2|]", key: "Am")[2].to_s).to eq "vii°/VII in A minor"
    end
  end

  describe "a flow of one voice" do
    let(:harmonies) { read("c e g e|d B G B|c4|]") }

    it "is read, a broken chord being a chord" do
      expect(numerals(harmonies)).to eq %w[I I I I V V V V I I I I]
    end

    it "has no bass, so every chord is in root position" do
      expect(harmonies.map { |harmony| harmony.chord.inversion }.uniq).to eq [0]
    end
  end

  describe "a flow of three voices" do
    let(:flow) { HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:1\ng4|g4|]\nV:2\nc4|d4|]\nV:3\nE4|G,4|]\n") }

    it "is read from every voice, the lowest being the bass" do
      expect(numerals(reader.harmonies)).to eq %w[I6 I6 I6 I6 V V V V]
      expect(pitches(reader.harmonies.first.notes)).to eq %w[G5 C5 E4]
    end

    it "is read from the voices it is narrowed to, the lowest of them being the bass" do
      narrowed = described_class.new(flow, voices: flow.voices.first(2))
      expect(numerals(narrowed.harmonies)).to eq %w[I I I I V64 V64 V64 V64]
      expect(pitches(narrowed.harmonies.first.notes)).to eq %w[G5 C5]
    end

    it "keeps the flow's keys when it is narrowed" do
      expect(described_class.new(flow, voices: flow.voices.first(1)).key_regions).to eq reader.key_regions
    end
  end

  describe "the key regions" do
    let(:flow) do
      flow_for(
        "c e g c'|f e d c|d ^f g b|a g ^f d|g b d ^f|g d ^f g|g d ^f2|g2 d2|e f g e|f d B d|c4|]",
        "C2 E2|F,2 G,2|G,2 B,2|D2 D2|G,2 B,2|G,2 D2|G,2 ^F,2|G,2 B,2|C2 C2|F,2 G,2|C4|]"
      )
    end

    it "reads one key for each bar, beginning and ending in the home key" do
      expect(reader.key_regions.map { |region| [region.bar_number, region.key.name] }).to eq [[1, "C major"], [3, "G major"], [9, "C major"]]
    end

    it "answers the key in force in a bar" do
      expect([1, 2, 3, 8, 9, 11].map { |bar_number| reader.key_at(bar_number).name })
        .to eq ["C major", "C major", "G major", "G major", "C major", "C major"]
    end

    it "answers the key in force at a position" do
      expect([reader.key_at("3:2").name, reader.key_at(flow.position(9, 1, 0)).name]).to eq ["G major", "C major"]
    end

    it "answers the first key before the first bar" do
      expect(reader.key_at(0).name).to eq "C major"
    end

    it "answers no key for a flow in which nothing sounds" do
      silent = described_class.new(HeadMusic::Content::Flow.new)
      expect([silent.key_regions, silent.key_at(1)]).to eq [[], nil]
    end
  end
end
