require "spec_helper"

describe HeadMusic::Content::Flow do
  subject(:flow) { described_class.new(name: "Fruit Salad") }

  its(:name) { is_expected.to eq "Fruit Salad" }

  it "defaults to the key of C major" do
    expect(flow.key_signature).to eq "C major"
  end

  it "defaults to 4/4" do
    expect(flow.meter).to eq "4/4"
  end

  its(:latest_bar_number) { is_expected.to eq 1 }
  its(:to_s) { is_expected.to eq "Fruit Salad — 0 voices" }
  its(:inspect) { is_expected.to eq "#<HeadMusic::Content::Flow Fruit Salad — 0 voices>" }

  its(:composer) { is_expected.to be_nil }
  its(:origin) { is_expected.to be_nil }
  its(:comments) { is_expected.to eq [] }

  context "when constructed with composer and origin" do
    subject(:flow) { described_class.new(name: "The Banshee", composer: "Traditional", origin: "Ireland") }

    its(:composer) { is_expected.to eq "Traditional" }
    its(:origin) { is_expected.to eq "Ireland" }
  end

  describe "#composer" do
    let(:bach) { HeadMusic::Content::Person.new(full_name: "Johann Sebastian Bach") }
    let(:cello_suite) do
      HeadMusic::Content::Work.new(
        title: "Cello Suite No. 1",
        catalog_number: "BWV 1007",
        credits: [HeadMusic::Content::Credit.new(person: bach, role: :composer)]
      )
    end

    context "when the flow cites a work and also carries an authored string" do
      subject(:flow) { described_class.new(name: "Prélude", composer: "Bach", work: cello_suite) }

      it "answers the work's composer" do
        expect(flow.composer).to eq "Johann Sebastian Bach"
      end
    end

    context "when the cited work has no composer credit" do
      subject(:flow) { described_class.new(name: "Prélude", composer: "Bach", work: lyricist_only_work) }

      let(:lyricist_only_work) do
        HeadMusic::Content::Work.new(
          title: "Anonymous Air",
          credits: [HeadMusic::Content::Credit.new(person: "W. S. Gilbert", role: :lyricist)]
        )
      end

      it "falls back to the authored string" do
        expect(flow.composer).to eq "Bach"
      end
    end

    context "when the flow cites no work" do
      subject(:flow) { described_class.new(name: "Prélude", composer: "Bach") }

      it "answers the authored string" do
        expect(flow.composer).to eq "Bach"
      end

      it "mints no work" do
        expect(flow.work).to be_nil
      end
    end
  end

  context "when constructed with a single comment string" do
    subject(:flow) { described_class.new(name: "The Banshee", comments: "collected in Clare") }

    it "coerces the string to one comment" do
      expect(flow.comments.map(&:to_s)).to eq ["collected in Clare"]
    end

    it "anchors the comment to the flow" do
      expect(flow.comments.first.flow).to eq flow
    end

    it "leaves the comment unpositioned" do
      expect(flow.comments.first.position).to be_nil
    end
  end

  context "when constructed with an array of comment strings" do
    subject(:flow) { described_class.new(name: "The Banshee", comments: ["collected in Clare", "also known as McMahon's"]) }

    it "coerces each string to a comment" do
      expect(flow.comments.map(&:to_s)).to eq ["collected in Clare", "also known as McMahon's"]
    end

    it "builds unpositioned comments" do
      expect(flow.comments.map(&:position)).to all(be_nil)
    end
  end

  describe "#add_comment" do
    context "without a position" do
      it "returns an unpositioned comment" do
        comment = flow.add_comment("play twice")
        expect(comment.position).to be_nil
      end

      it "appends the comment to the collection" do
        comment = flow.add_comment("play twice")
        expect(flow.comments).to include(comment)
      end
    end

    context "with a position" do
      it "anchors the comment at that position" do
        comment = flow.add_comment("the turn", "2:1")
        expect(comment.position.to_s).to eq "2:1:000"
      end
    end
  end

  context "with some voice events" do
    let(:voice) { flow.add_voice(role: "melody") }

    before do
      voice.place("0:4", "quarter", "C4")
      voice.place("1:1", :eighth, "C4")
      voice.place("1:1:480", :eighth, "E4")
      voice.place("1:4", :eighth, "A3")
      voice.place("1:4:480", :eighth, "G3")
      voice.place("2:1", :eighth, "A3")
      voice.place("2:1:480", :eighth, "C4")
    end

    its(:latest_bar_number) { is_expected.to eq 2 }
    its(:to_s) { is_expected.to eq "Fruit Salad — 1 voice" }
  end

  context "when the meter changes" do
    before do
      flow.change_meter(9, "6/8")
    end

    it "starts in the original meter" do
      expect(flow.meter_at(1)).to eq "4/4"
    end

    it "remains in the original meter before the change" do
      expect(flow.meter_at(8)).to eq "4/4"
    end

    it "switches to the new meter at the change" do
      expect(flow.meter_at(9)).to eq "6/8"
    end

    it "continues on with the new meter after the change" do
      expect(flow.meter_at(15)).to eq "6/8"
    end

    it "measures each bar in its own meter" do
      expect([flow.bar_length(8), flow.bar_length(9)]).to eq [1, Rational(3, 4)]
    end

    it "measures a span across the change on its meter scale" do
      subticks = [flow.position("8:1"), flow.position("10:1")].map { |position| flow.meter_scale.subticks_at(position) }
      expect(Rational(subticks.last - subticks.first, HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_WHOLE)).to eq Rational(7, 4)
    end
  end

  context "when the key signature changes at bar zero" do
    it "does not raise" do
      expect { flow.change_key_signature(0, "G major") }.not_to raise_error
    end

    it "records the key signature change" do
      flow.change_key_signature(0, "G major")
      expect(flow.key_signature_at(0)).to eq "G major"
    end

    it "applies the key signature to later bars" do
      flow.change_key_signature(0, "G major")
      expect(flow.key_signature_at(5)).to eq "G major"
    end
  end

  context "when the meter changes at bar zero" do
    it "does not raise" do
      expect { flow.change_meter(0, "6/8") }.not_to raise_error
    end

    it "records the meter change" do
      flow.change_meter(0, "6/8")
      expect(flow.meter_at(0)).to eq "6/8"
    end

    it "applies the meter to later bars" do
      flow.change_meter(0, "6/8")
      expect(flow.meter_at(5)).to eq "6/8"
    end
  end

  describe "the tempo" do
    it "opens at quarter = 120 when none is given" do
      expect([flow.tempo.beat_value.to_s, flow.tempo.beats_per_minute]).to eq ["quarter", 120.0]
    end

    it "takes an opening tempo the way it takes a meter" do
      expect(described_class.new(tempo: "allegro").tempo.beats_per_minute).to eq 120.0
      expect(described_class.new(tempo: "half = 60").tempo.beat_value.to_s).to eq "half"
    end

    it "takes a Tempo as well as a name" do
      tempo = HeadMusic::Rudiment::Tempo.new("half", 72.5)
      expect(described_class.new(tempo: tempo).tempo).to be tempo
    end
  end

  describe "#change_tempo" do
    before { flow.change_tempo(3, "quarter = 96") }

    it "changes the tempo from that bar" do
      expect([flow.tempo_at(2).beats_per_minute, flow.tempo_at(3).beats_per_minute]).to eq [120.0, 96.0]
    end

    it "reports the change by bar" do
      expect(flow.tempo_changes.keys).to eq [3]
      expect(flow.tempo_change_at(3).beats_per_minute).to eq 96.0
    end

    it "allocates the bar it changes in, so a pickup bar joins the range" do
      flow.change_tempo(0, "quarter = 60")
      expect(flow.earliest_bar_number).to eq 0
    end

    it "refuses a position, since a change falls on a downbeat" do
      expect { flow.change_tempo("3:1", "quarter = 96") }.to raise_error(ArgumentError, /bar number/)
    end
  end

  # 20.x cleared a change by passing nil. Clearing now has its own verb, and
  # nil is refused where it is passed rather than reaching a rudiment getter.
  describe "removing an authored change" do
    before do
      flow.change_meter(3, "3/4")
      flow.change_key_signature(3, "G major")
      flow.change_tempo(3, "quarter = 96")
    end

    it "answers the removed value and reverts what is in force" do
      expect(flow.remove_meter_change(3)).to eq HeadMusic::Rudiment::Meter.get("3/4")
      expect([flow.meter_at(3), flow.meter_changes]).to eq [HeadMusic::Rudiment::Meter.get("4/4"), {}]
    end

    it "removes a key signature change" do
      flow.remove_key_signature_change(3)
      expect([flow.key_signature_at(3).name, flow.key_signature_changes]).to eq ["C major", {}]
    end

    it "removes a tempo change" do
      flow.remove_tempo_change(3)
      expect([flow.tempo_at(3).beats_per_minute, flow.tempo_changes]).to eq [120.0, {}]
    end

    it "answers nil where nothing was authored" do
      expect(flow.remove_meter_change(5)).to be_nil
    end

    it "refuses nil as a change, pointing at the remover" do
      expect { flow.change_meter(3, nil) }.to raise_error ArgumentError, /got nil; to clear an authored change, use #remove_meter_change/
      expect { flow.change_key_signature(3, nil) }.to raise_error ArgumentError, /use #remove_key_signature_change/
      expect { flow.change_tempo(3, nil) }.to raise_error ArgumentError, /use #remove_tempo_change/
    end
  end

  describe "#last_sounding_bar_number" do
    let(:voice) { flow.add_voice }

    it "is the latest bar when the music ends at its barline" do
      voice.place("2:1:000", :whole, "C4")
      expect(flow.last_sounding_bar_number).to eq 2
    end

    it "is the bar a note tied across the barline ends in" do
      voice.place("2:3:000", :whole, "C4")
      expect(flow.last_sounding_bar_number).to eq 3
    end

    it "is the latest bar when there is no music" do
      expect(flow.last_sounding_bar_number).to eq 1
    end
  end

  describe "#bar" do
    it "answers the bar with that number" do
      expect(flow.bar(4).number).to eq 4
    end

    it "answers the same bar each time" do
      expect(flow.bar(4)).to equal flow.bars(4).last
    end
  end

  describe "#to_abc" do
    it "renders an ABC tune string" do
      expect(flow.to_abc).to start_with "X:1\nT:Fruit Salad\n"
    end

    it "passes options through to the renderer" do
      expect(flow.to_abc(reference_number: 12)).to start_with "X:12\n"
    end

    it "propagates render errors" do
      flow.change_meter(flow.last_sounding_bar_number + 1, "3/4")
      expect { flow.to_abc }.to raise_error(HeadMusic::Notation::ABC::RenderError)
    end
  end

  describe "#to_musicxml" do
    it "renders a MusicXML document string" do
      flow.add_voice
      expect(flow.to_musicxml).to include "<work-title>Fruit Salad</work-title>"
    end

    it "propagates render errors" do
      expect { flow.to_musicxml }.to raise_error(HeadMusic::Notation::MusicXML::RenderError)
    end

    it "rejects options until the renderer defines some" do
      flow.add_voice
      expect { flow.to_musicxml(transpose: 1) }.to raise_error(ArgumentError)
    end
  end

  context "when the key signature changes" do
    before do
      flow.change_key_signature(9, "G major")
    end

    it "starts in the original key signature" do
      expect(flow.key_signature_at(1)).to eq "C major"
    end

    it "remains in the original key signature before the change" do
      expect(flow.key_signature_at(8)).to eq "C major"
    end

    it "switches to the new key signature at the change" do
      expect(flow.key_signature_at(9)).to eq "G major"
    end

    it "continues on with the new key signature after the change" do
      expect(flow.key_signature_at(15)).to eq "G major"
    end
  end

  describe "#to_lilypond" do
    it "renders a LilyPond document string" do
      flow.add_voice
      expect(flow.to_lilypond).to include %(title = "Fruit Salad")
    end

    it "propagates render errors" do
      expect { flow.to_lilypond }.to raise_error(HeadMusic::Notation::LilyPond::RenderError)
    end

    it "rejects options until the renderer defines some" do
      flow.add_voice
      expect { flow.to_lilypond(transpose: 1) }.to raise_error(ArgumentError)
    end
  end

  describe "#to_mei" do
    it "renders an MEI document string" do
      flow.add_voice.place("1:1", :whole, "C4")
      expect(flow.to_mei).to include %(<mdiv xml:id="m1" label="Fruit Salad">)
    end

    it "propagates render errors" do
      expect { flow.to_mei }.to raise_error(HeadMusic::Notation::MEI::RenderError)
    end

    it "passes its options to the renderer" do
      flow.add_voice.place("1:1", :whole, "C4")
      expect(flow.to_mei(arranger: "Ann")).to include %(<persName role="arranger">Ann</persName>)
    end
  end

  describe "#to_kern" do
    it "renders a **kern document string" do
      flow.add_voice.place("1:1", :whole, "C4")
      expect(flow.to_kern).to include "!!!OTL: Fruit Salad\n**kern\n"
    end

    it "propagates render errors" do
      expect { flow.to_kern }.to raise_error(HeadMusic::Notation::Kern::RenderError)
    end

    it "passes its options to the renderer" do
      flow.add_part(instrument: "clarinet").add_voice.place("1:1", :whole, "C4")
      expect { flow.to_kern(transposed: true) }.to raise_error(HeadMusic::Notation::Kern::RenderError, /concert pitch/)
    end
  end

  describe "#to_h" do
    subject(:hash) { flow.to_h }

    let(:flow) do
      described_class.new(name: "Salad Days", key_signature: "D major", meter: "3/4", composer: "Trad.", origin: "Ireland")
    end
    let(:expected_voices) do
      [
        {
          "role" => "melody",
          "voice_events" => [
            {"position" => "1:1:000", "rhythmic_value" => "quarter", "sounds" => ["D4"]},
            {"position" => "1:2:000", "rhythmic_value" => "quarter", "sounds" => []}
          ]
        }
      ]
    end
    let(:expected_attributes) do
      {"name" => "Salad Days", "composer" => "Trad.", "origin" => "Ireland"}
    end
    let(:expected_timeline) do
      {
        "meter" => "3/4",
        "key_signature" => "D major",
        "tempo" => {"beat_value" => "quarter", "beats_per_minute" => 120.0},
        "meter_changes" => [{"number" => 2, "meter" => "6/8"}],
        "key_signature_changes" => [],
        "tempo_changes" => [],
        "tempo_ramps" => [],
        "a_tempos" => [],
        "fermatas" => []
      }
    end

    before do
      voice = flow.add_voice(role: "melody")
      voice.place("1:1", :quarter, "D4")
      voice.place("1:2", :quarter)
      flow.change_meter(2, "6/8")
      flow.add_comment("with feeling", "1:1")
    end

    it "carries schema version 4" do
      expect(hash["schema_version"]).to eq 5
    end

    it "includes all top-level keys" do
      expect(hash.keys).to contain_exactly(
        "schema_version", "name", "composer", "origin", "work", "source", "timeline", "parts", "bars", "comments"
      )
    end

    it "serializes the attributes as parseable strings" do
      expect(hash).to include expected_attributes
    end

    it "serializes the timeline with its changes" do
      expect(hash["timeline"]).to eq expected_timeline
    end

    it "serializes the voices with their voice events" do
      expect(hash["parts"].flat_map { |part| part["voices"] }).to eq expected_voices
    end

    # A part with no instrument and no authored staves is its voices alone.
    it "serializes a part sparsely" do
      expect(hash["parts"].map(&:keys)).to eq [["voices"]]
    end

    # The bar is allocated by the meter change, but carries no state of its own.
    it "serializes no bars where only the timeline changed" do
      expect(hash["bars"]).to eq []
    end

    it "serializes the comments" do
      expect(hash["comments"]).to eq [{"text" => "with feeling", "position" => "1:1:000"}]
    end

    it "contains only JSON-safe values" do
      expect(JSON.parse(hash.to_json)).to eq hash
    end

    context "without composer, origin, changes, or comments" do
      subject(:hash) { described_class.new(name: "Plain").to_h }

      let(:expected_defaults) do
        {"composer" => nil, "origin" => nil, "work" => nil, "source" => nil, "parts" => [], "bars" => [], "comments" => []}
      end

      it "emits nils and empty collections rather than omitting keys" do
        expect(hash).to include expected_defaults
      end
    end
  end

  describe ".from_h" do
    let(:original) do
      flow = described_class.new(name: "Round Trip", key_signature: "G major", meter: "4/4")
      voice = flow.add_voice(role: :melody)
      voice.place("1:1", :quarter, "G4")
      voice.place("1:2", :quarter, "B4")
      voice.place("1:2", :quarter, "D5")
      voice.place("1:3", :eighth)
      voice.place("1:3:480", "eighth tied to quarter", "F♯4")
      flow.change_meter(2, "6/8")
      flow.change_key_signature(2, "D major")
      flow.bars(1).last.starts_repeat = true
      flow.bars(2).last.ends_repeat_after_num_plays = 2
      flow.add_comment("first strain", "1:1")
      flow.add_comment("unpositioned")
      flow
    end

    def single_voice_event_hash(voice_event_hash)
      {
        "schema_version" => 5,
        "parts" => [{"voices" => [{"role" => nil, "voice_events" => [voice_event_hash]}]}]
      }
    end

    it "rebuilds an equivalent flow" do
      expect(described_class.from_h(original.to_h).to_h).to eq original.to_h
    end

    it "accepts a symbol-keyed hash" do
      hash = {schema_version: 5, name: "Symbolic", parts: [], bars: [], comments: []}
      expect(described_class.from_h(hash).name).to eq "Symbolic"
    end

    it "ignores unknown top-level keys" do
      hash = original.to_h.merge("mood" => "wistful")
      expect(described_class.from_h(hash).to_h).to eq original.to_h
    end

    it "raises on non-Hash input" do
      expect { described_class.from_h("nope") }.to raise_error(ArgumentError, /expected a Hash/)
    end

    it "raises on a missing schema_version" do
      expect { described_class.from_h({}) }.to raise_error(ArgumentError, /unsupported schema_version: nil/)
    end

    it "raises on a string schema_version" do
      expect { described_class.from_h("schema_version" => "1") }
        .to raise_error(ArgumentError, /unsupported schema_version: "1"/)
    end

    it "raises on an unsupported schema_version" do
      expect { described_class.from_h("schema_version" => 6) }
        .to raise_error(ArgumentError, /unsupported schema_version: 6/)
    end

    it "raises with path context on an unknown pitch" do
      hash = single_voice_event_hash("position" => "1:1:000", "rhythmic_value" => "quarter", "sounds" => ["H#4"])
      expect { described_class.from_h(hash) }
        .to raise_error(ArgumentError, 'parts[0].voices[0].voice_events[0].sounds[0]: unknown pitch "H#4"')
    end

    it "raises with path context on an unknown rhythmic value" do
      hash = single_voice_event_hash("position" => "1:1:000", "rhythmic_value" => "flurble", "sounds" => ["C4"])
      expect { described_class.from_h(hash) }
        .to raise_error(ArgumentError, /parts\[0\]\.voices\[0\]\.voice_events\[0\]: unknown rhythmic value "flurble"/)
    end

    it "raises with path context on a negative bar number" do
      hash = {"schema_version" => 5, "bars" => [{"number" => -1}]}
      expect { described_class.from_h(hash) }
        .to raise_error(ArgumentError, /bars\[0\]: bar number must be an Integer of at least 0/)
    end

    it "raises with path context on a non-integer bar number" do
      hash = {"schema_version" => 5, "bars" => [{"number" => "2"}]}
      expect { described_class.from_h(hash) }.to raise_error(ArgumentError, /bars\[0\]: bar number/)
    end

    it "raises with path context on an unparseable meter" do
      hash = {"schema_version" => 5, "timeline" => {"meter_changes" => [{"number" => 2, "meter" => "garbage"}]}}
      expect { described_class.from_h(hash) }
        .to raise_error(ArgumentError, /timeline\.meter_changes\[0\]: unknown meter "garbage"/)
    end

    it "raises with path context on an unparseable key signature" do
      hash = {"schema_version" => 5, "timeline" => {"key_signature" => "garbage nonsense"}}
      expect { described_class.from_h(hash) }
        .to raise_error(ArgumentError, /timeline\.key_signature: unknown key signature "garbage nonsense"/)
    end
  end

  describe "#to_json and .from_json" do
    it "round-trips through a JSON string" do
      flow.add_voice(role: "melody").place("1:1", :quarter, "C4")
      restored = described_class.from_json(flow.to_json)
      expect(restored.to_h).to eq flow.to_h
    end
  end

  describe "#position_at" do
    def position_at(bar_number, offset)
      flow.position_at(bar_number, offset).to_s
    end

    {0 => "3:1:000", Rational(1, 4) => "3:2:000", Rational(5, 8) => "3:3:480", Rational(3, 32) => "3:1:360"}.each do |offset, code|
      it "places #{offset} of a whole note into a 4/4 bar at #{code}" do
        expect(position_at(3, offset)).to eq code
      end
    end

    context "with a compound meter" do
      subject(:flow) { described_class.new(meter: "6/8") }

      {Rational(3, 8) => "2:4:000", Rational(5, 8) => "2:6:000", Rational(11, 16) => "2:6:240"}.each do |offset, code|
        it "places #{offset} of a whole note into a 6/8 bar at #{code}, counting eighths" do
          expect(position_at(2, offset)).to eq code
        end
      end
    end

    it "carries a fraction of a tick into subticks" do
      expect(position_at(1, Rational(1, 7680))).to eq "1:1:000:120"
    end

    ["4:3:240", "4:3:240:007"].each do |code|
      it "inverts Position#offset_in_bar at #{code}" do
        position = flow.position(code)
        expect(flow.position_at(4, position.offset_in_bar)).to eq position
      end
    end
  end
end
