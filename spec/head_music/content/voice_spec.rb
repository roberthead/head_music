require "spec_helper"

describe HeadMusic::Content::Voice do
  subject(:voice) { described_class.new(flow: flow) }

  let(:flow) { HeadMusic::Content::Flow.new }

  its(:flow) { is_expected.to eq flow }

  describe "#place" do
    let(:position) do
      HeadMusic::Content::Position.new(flow, "5:1:0")
    end

    it "adds a voice event" do
      expect do
        voice.place(position, :quarter)
      end.to change {
        voice.voice_events.length
      }.by 1
    end

    describe "sorting" do
      let!(:fifth_method_position) { voice.place(HeadMusic::Content::Position.new(flow, "5:1:0"), :quarter) }
      let!(:fourth_method_position) { voice.place(HeadMusic::Content::Position.new(flow, "4:3:0"), :quarter) }

      it "sorts by position" do
        expect(voice.voice_events).to eq [fourth_method_position, fifth_method_position]
      end
    end

    context "when multiple notes are placed at the same position" do
      before do
        voice.place("1:1", :quarter, "C4")
        voice.place("1:1", :quarter, "E4")
        voice.place("1:1", :quarter, "G4")
      end

      it "merges them into one chord voice event, preserving voice event order" do
        expect(voice.voice_events.length).to eq 1
        expect(voice.voice_events.first.pitches.map(&:to_s)).to eq %w[C4 E4 G4]
      end
    end

    context "when a pitch is placed again at the same position" do
      before do
        voice.place("1:1", :quarter, %w[C4 E4])
        voice.place("1:1", :quarter, "C4")
      end

      it "is idempotent" do
        expect(voice.voice_events.first.pitches.map(&:to_s)).to eq %w[C4 E4]
      end
    end

    context "when a note is placed on a same-duration rest" do
      before do
        voice.place("1:1", :quarter)
        voice.place("1:1", :quarter, "C4")
      end

      it "turns the rest into a note" do
        expect(voice.voice_events.length).to eq 1
        expect(voice.voice_events.first).to be_note
      end
    end

    context "when a rest is placed on a same-duration note" do
      before do
        voice.place("1:1", :quarter, "C4")
        voice.place("1:1", :quarter)
      end

      it "leaves the note unchanged" do
        expect(voice.voice_events.length).to eq 1
        expect(voice.voice_events.first.pitches.map(&:to_s)).to eq %w[C4]
      end
    end

    context "when the durations differ at one position" do
      before { voice.place("1:1", :half, "C4") }

      it "raises ArgumentError naming both durations and the position" do
        expect { voice.place("1:1", :quarter, "E4") }
          .to raise_error(ArgumentError, "cannot place a quarter at 1:1:000: position occupied by a half")
      end
    end

    context "when merging into an existing voice event" do
      it "returns the existing voice event" do
        first = voice.place("1:1", :quarter, "C4")
        second = voice.place("1:1", :quarter, "E4")
        expect(second).to be first
      end
    end

    context "when given an array of pitches" do
      it "creates exactly one voice event" do
        expect do
          voice.place("2:1", :half, %w[C4 E4 G4])
        end.to change { voice.voice_events.length }.by 1
      end
    end

    context "when notes are placed out of positional order around a chord" do
      before do
        voice.place("2:1", :quarter, "C4")
        voice.place("2:1", :quarter, "E4")
        voice.place("2:1", :quarter, "G4")
        voice.place("1:1", :quarter, "B3")
      end

      it "sorts by position and merges the co-positioned pitches" do
        expect(voice.voice_events.map { |voice_event| voice_event.pitches.map(&:to_s) }).to eq [["B3"], %w[C4 E4 G4]]
      end
    end

    context "when many notes arrive in shuffled order" do
      let(:positions) { (1..40).map { |bar| "#{bar}:1:000" } }

      before do
        positions.shuffle(random: Random.new(1)).each { |position| voice.place(position, :whole, "C4") }
      end

      it "keeps them in position order" do
        expect(voice.voice_events.map { |voice_event| voice_event.position.to_s }).to eq positions
      end

      it "merges a repeat of each position rather than adding one" do
        expect { positions.each { |position| voice.place(position, :whole, "E4") } }
          .not_to change(voice.voice_events, :length)
      end
    end
  end

  describe "#next_position" do
    context "when there are notes" do
      before do
        voice.place(HeadMusic::Content::Position.new(flow, "1:1:0"), :quarter, "C")
        voice.place(HeadMusic::Content::Position.new(flow, "1:2:0"), :quarter, "D")
        voice.place(HeadMusic::Content::Position.new(flow, "1:3:0"), :quarter, "E")
      end

      it "returns the position after the last note" do
        expect(voice.next_position).to eq HeadMusic::Content::Position.new(flow, "1:4:0")
      end
    end

    context "when there are no notes" do
      it "returns the first position" do
        expect(voice.next_position).to eq HeadMusic::Content::Position.new(flow, "1:1:0")
      end
    end
  end

  describe "#notes, #note_events, and #rest_events" do
    let!(:first_beat_d) { voice.place(HeadMusic::Content::Position.new(flow, "1:1:0"), :quarter, "D") }
    let!(:second_beat_rest) { voice.place(HeadMusic::Content::Position.new(flow, "1:2:0"), :quarter) }
    let!(:third_beat_g) { voice.place(HeadMusic::Content::Position.new(flow, "1:3:0"), :quarter, "G") }
    let!(:fourth_beat_rest) { voice.place(HeadMusic::Content::Position.new(flow, "1:4:0"), :quarter) }

    its(:notes) { are_expected.to eq [first_beat_d, third_beat_g] }
    its(:note_events) { are_expected.to eq [first_beat_d, third_beat_g] }
    its(:rest_events) { are_expected.to eq [second_beat_rest, fourth_beat_rest] }

    it "counts an unpitched note event among the note events but not the notes" do
      drum = voice.place("2:1", :quarter, "snare drum")
      expect([voice.note_events.include?(drum), voice.notes.include?(drum)]).to eq [true, false]
    end
  end

  describe "#notes with unpitched sounds" do
    let!(:pitched_note) { voice.place("1:1", :quarter, "C4") }
    let!(:mixed_voice_event) { voice.place("1:4", :quarter, ["E4", HeadMusic::Rudiment::UnpitchedSound.get("snare drum")]) }

    before do
      voice.place("1:2", :quarter, HeadMusic::Rudiment::UnpitchedSound.get)
      voice.place("1:3", :quarter, HeadMusic::Rudiment::UnpitchedSound.get("snare drum"))
    end

    it "excludes unpitched-only voice events but includes mixed voice events" do
      expect(voice.notes).to eq [pitched_note, mixed_voice_event]
    end
  end

  describe "#place onto a marked note event" do
    before do
      voice.place("1:1", :quarter, "C5").articulate(:staccato).embellish(:trill).note_dynamic = :sfz
      voice.place("1:1", :quarter, "E5")
    end

    it "keeps the existing event's markings when a chord tone joins it" do
      expect(voice.voice_events.first).to have_attributes(
        articulations: [HeadMusic::Rudiment::Articulation.get(:staccato)],
        ornaments: [HeadMusic::Rudiment::Ornament.get(:trill)],
        note_dynamic: HeadMusic::Rudiment::Dynamic.get(:sfz)
      )
    end
  end

  describe "#dynamic_at" do
    let(:part) { voice.part }

    before do
      voice.place("1:1", :whole, "C5")
      voice.place("2:1", :half, "D5")
      voice.place("2:3", :half)
      voice.place("3:1", :whole, "E5")
      voice.place("4:1", :whole, "F5")
    end

    def level_at(position)
      voice.dynamic_at(position)&.name_key
    end

    it "is nil before anything is written" do
      expect(level_at("1:1")).to be_nil
    end

    it "answers a voice event's level at and after its position" do
      voice.place_dynamic("2:1", :mf)
      expect(%w[1:4 2:1 4:1].map { |position| level_at(position) }).to eq [nil, "mf", "mf"]
    end

    it "takes a level under a held note" do
      voice.place_dynamic("1:3", :p)
      expect([level_at("1:1"), level_at("1:3")]).to eq [nil, "p"]
    end

    it "takes a level under a rest" do
      voice.place_dynamic("2:4", :pp)
      expect(level_at("3:1")).to eq "pp"
    end

    it "takes a part's level" do
      part.place_dynamic("2:1", :f)
      expect(level_at("3:1")).to eq "f"
    end

    it "prefers the later of the part's and the voice's levels" do
      voice.place_dynamic("1:1", :p)
      part.place_dynamic("3:1", :f)
      expect([level_at("2:1"), level_at("3:1")]).to eq %w[p f]
    end

    it "prefers the voice's own level at the same position" do
      part.place_dynamic("2:1", :f)
      voice.place_dynamic("2:1", :pp)
      expect(level_at("2:1")).to eq "pp"
    end

    it "accepts a Position" do
      voice.place_dynamic("1:1", :mp)
      expect(voice.dynamic_at(flow.position("1:1")).name_key).to eq "mp"
    end

    context "with an fp" do
      before do
        voice.place_dynamic("1:1", :f)
        voice.voice_events[1].note_dynamic = :fp
      end

      it "puts p in force from the fp note" do
        expect([level_at("1:4"), level_at("2:1"), level_at("3:1")]).to eq %w[f p p]
      end

      it "beats a level at the fp note's own position" do
        voice.place_dynamic("2:1", :ff)
        expect(level_at("2:2")).to eq "p"
      end

      it "gives way to a later level" do
        voice.place_dynamic("3:1", :f)
        expect(level_at("4:1")).to eq "f"
      end

      it "sets p only for its own voice" do
        other = part.add_voice
        other.place("1:1", :whole, "C4")
        other.place("2:1", :whole, "D4")
        part.place_dynamic("1:1", :mf)
        expect(other.dynamic_at("2:1").name_key).to eq "mf"
      end
    end

    it "leaves the level alone at an sfz" do
      voice.place_dynamic("1:1", :mp)
      voice.voice_events[1].note_dynamic = :sfz
      expect(level_at("2:1")).to eq "mp"
    end

    it "refuses two levels at one position, however it is spelled" do
      voice.place_dynamic("2:1", :p)
      expect { voice.place_dynamic("2:1:000", :f) }
        .to raise_error(ArgumentError, "a dynamic is already placed at 2:1:000")
    end

    it "lists the voice's dynamic events in position order" do
      voice.place_dynamic("3:1", :f)
      voice.place_dynamic("1:1", :p)
      expect(voice.dynamic_events.map(&:to_s)).to eq ["p at 1:1:000", "f at 3:1:000"]
    end

    it "leaves the voice events and their continuity alone" do
      voice.place_dynamic("1:3", :p)
      expect([voice.voice_events.length, voice.first_gap]).to eq [5, nil]
    end
  end

  describe "#place with sounds" do
    it "accepts a bare unpitched instrument name" do
      voice_event = voice.place("1:1", :quarter, "snare drum")
      expect(voice_event.sounds.map(&:name_key)).to eq [:snare_drum]
    end

    it "accepts the generic unpitched sound" do
      voice_event = voice.place("1:1", :quarter, HeadMusic::Rudiment::UnpitchedSound.get)
      expect(voice_event).to be_unpitched_note
    end

    it "accepts an instrument-backed unpitched sound" do
      voice_event = voice.place("1:1", :quarter, HeadMusic::Rudiment::UnpitchedSound.get("bass drum"))
      expect(voice_event.sounds.map(&:name_key)).to eq [:bass_drum]
    end

    it "accepts an unpitched instrument instance" do
      voice_event = voice.place("1:1", :quarter, HeadMusic::Instruments::Instrument.get("snare drum"))
      expect(voice_event).to be_unpitched_note
    end

    it "accepts a pitched instrument instance as an unpitched hit" do
      voice_event = voice.place("1:1", :quarter, HeadMusic::Instruments::Instrument.get("violin"))
      expect(voice_event.sounds.map(&:name_key)).to eq [:violin]
      expect(voice_event).not_to be_pitched
    end

    it "accepts a mixed array of pitches and unpitched sounds" do
      voice_event = voice.place("1:1", :quarter, ["C4", HeadMusic::Rudiment::UnpitchedSound.get("snare drum")])
      expect(voice_event.pitches.map(&:to_s)).to eq ["C4"]
      expect(voice_event.sounds.length).to eq 2
    end

    it "raises for a bare pitched instrument name" do
      expect { voice.place("1:1", :quarter, "violin") }.to raise_error(ArgumentError, /pitched instrument/)
    end

    it "places a note event for sounds and a rest event for none" do
      expect([voice.place("1:1", :quarter, "C4"), voice.place("1:2", :quarter)].map(&:class))
        .to eq [HeadMusic::Content::NoteEvent, HeadMusic::Content::RestEvent]
    end

    context "when a position already holds a rest" do
      let!(:rest) { voice.place("1:1", :quarter).tap { |event| event.beam_break_before = true } }

      it "replaces the rest with a note placed there" do
        note = voice.place("1:1", :quarter, "C4")
        expect(voice.voice_events).to eq [note]
        expect(note).to be_a HeadMusic::Content::NoteEvent
      end

      it "keeps the rest's beam flag on the note that replaces it" do
        expect(voice.place("1:1", :quarter, "C4").beam_break_before).to be true
      end

      it "leaves the rest alone when another rest is placed there" do
        expect(voice.place("1:1", :quarter)).to be rest
      end

      it "raises for a note of another length" do
        expect { voice.place("1:1", :half, "C4") }
          .to raise_error(ArgumentError, "cannot place a half at 1:1:000: position occupied by a quarter")
      end
    end

    it "leaves a note alone when a rest is placed at its position" do
      note = voice.place("1:1", :quarter, "C4")
      expect(voice.place("1:1", :quarter)).to be note
      expect(note.pitches.map(&:to_s)).to eq ["C4"]
    end

    it "merges a pitched voice event into an unpitched one at the same position" do
      voice.place("1:1", :quarter, "snare drum")
      voice_event = voice.place("1:1", :quarter, "C4")
      expect(voice.voice_events.length).to eq 1
      expect(voice_event).to be_pitched
      expect(voice_event.sounds.length).to eq 2
    end
  end

  describe "#notes_not_in_key" do
    context "with some accidentals" do
      before do
        %w[C D E F# G E C Bb3 C].each.with_index(1) do |pitch, bar|
          voice.place("#{bar}:1", :whole, pitch)
        end
      end

      it "returns the notes not in the key" do
        expect(voice.notes_not_in_key.map(&:pitch)).to eq %w[F#4 Bb3]
      end
    end
  end

  describe "melody" do
    before do
      %w[G3 C4 D4 Eb4 F4 Eb G3].each.with_index(1) do |pitch, bar|
        voice.place("#{bar}:1", :whole, pitch)
      end
    end

    it "determines the intervals" do
      expect(voice.melodic_intervals.map(&:shorthand)).to eq %w[P4 M2 m2 M2 M2 m6]
    end

    its(:range) { is_expected.to eq "minor seventh" }
    its(:highest_pitch) { is_expected.to eq "F4" }
    its(:lowest_pitch) { is_expected.to eq "G3" }
    its(:highest_notes) { are_expected.to eq [voice.notes[4]] }
    its(:lowest_notes) { is_expected.to eq [voice.notes.first, voice.notes.last] }
    its(:leaps) { are_expected.to eq [voice.melodic_note_pairs[0], voice.melodic_note_pairs[5]] }
    its(:large_leaps) { are_expected.to eq [voice.melodic_note_pairs[0], voice.melodic_note_pairs[5]] }
    its(:to_s) { is_expected.to eq "G3 C4 D4 E♭4 F4 E♭4 G3" }
    its(:inspect) { is_expected.to eq "#<HeadMusic::Content::Voice G3 C4 D4 E♭4 F4 E♭4 G3>" }
  end

  describe "#melodic_line" do
    before do
      voice.place("1:1", :whole, "C4")
      voice.place("2:1", :whole, "E4")
    end

    it "reads the melody as it stands when first asked" do
      expect(voice.melodic_note_pairs.length).to eq 1
    end

    it "rereads the melody after a later placing" do
      voice.melodic_note_pairs
      voice.place("3:1", :whole, "G4")
      expect(voice.melodic_note_pairs.length).to eq 2
    end

    it "rereads the intervals after a later placing" do
      voice.melodic_intervals
      voice.place("3:1", :whole, "G4")
      expect(voice.melodic_intervals.map(&:shorthand)).to eq %w[M3 m3]
    end

    it "passes grace notes by" do
      voice.voice_events.last.add_grace_note("F4", :sixteenth, slashed: true).add_grace_note("D4", :eighth, tied: true)
      expect([voice.notes.length, voice.voice_events.length, voice.melodic_intervals.map(&:shorthand)]).to eq [2, 2, %w[M3]]
    end
  end

  describe "#melodic_note_pairs" do
    context "when a note precedes a chord" do
      before do
        voice.place("1:1", :quarter, "C4")
        voice.place("1:2", :quarter, %w[F3 A3 C4 F4])
      end

      it "uses the chord's top pitch" do
        expect(voice.melodic_note_pairs.first.pitches.map(&:to_s)).to eq %w[C4 F4]
      end
    end
  end

  context "when a role is provided" do
    subject(:voice) { described_class.new(flow: flow, role: "Cantus Firmus") }

    before do
      %w[G3 C4 D4 Eb4 F4 Eb G3].each.with_index(1) do |pitch, bar|
        voice.place("#{bar}:1", :whole, pitch)
      end
    end

    it { is_expected.to be_cantus_firmus }

    its(:role) { is_expected.to eq "Cantus Firmus" }
    its(:to_s) { is_expected.to eq "Cantus Firmus: G3 C4 D4 E♭4 F4 E♭4 G3" }
  end

  describe "note_at" do
    subject { voice.note_at(position) }

    let(:pitches) { %w[C E G F A G E D C] }

    before do
      pitches.each.with_index(1) do |pitch, bar|
        voice.place("#{bar}:1", :whole, pitch)
      end
    end

    context "for a downbeat with a note" do
      let(:position) { HeadMusic::Content::Position.new(flow, "5:1:000") }

      its(:pitch) { is_expected.to eq "A4" }
    end

    context "for an offbeat in the middle of the duration of a note" do
      let(:position) { HeadMusic::Content::Position.new(flow, "5:2:000") }

      its(:pitch) { is_expected.to eq "A4" }
    end

    context "for a tick in the middle of the duration of a note" do
      let(:position) { HeadMusic::Content::Position.new(flow, "5:1:001") }

      its(:pitch) { is_expected.to eq "A4" }
    end

    context "for a downbeat where there is no note" do
      let(:pitches) { ["C", "E", "G", "F", nil, "G", "E", "D", "C"] }
      let(:position) { HeadMusic::Content::Position.new(flow, "5:1:000") }

      it { is_expected.to be_nil }
    end
  end

  describe "notes_during" do
    subject(:notes_during) { voice.notes_during(voice_event) }

    let(:pitches) { %w[C E G F A G E D C] }
    let(:voice_event) { HeadMusic::Content::RestEvent.new(described_class.new(flow: flow), position, rhythmic_value) }

    before do
      pitches.each.with_index(1) do |pitch, bar|
        voice.place("#{bar}:1", :whole, pitch)
      end
    end

    context "for a downbeat with a note" do
      let(:position) { HeadMusic::Content::Position.new(flow, "5:1:000") }
      let(:rhythmic_value) { :quarter }

      specify do
        expect(notes_during.map(&:to_s)).to match ["whole A4 at 5:1:000"]
      end
    end

    context "for an offbeat in the middle of the duration of a note" do
      let(:position) { HeadMusic::Content::Position.new(flow, "5:2:000") }
      let(:rhythmic_value) { :quarter }

      specify do
        expect(notes_during.map(&:to_s)).to match ["whole A4 at 5:1:000"]
      end
    end

    context "for a tick in the middle of the duration of a note" do
      let(:position) { HeadMusic::Content::Position.new(flow, "5:1:001") }
      let(:rhythmic_value) { :"thirty-second" }

      specify do
        expect(voice.notes_during(voice_event).map(&:to_s)).to match ["whole A4 at 5:1:000"]
      end
    end

    context "for a downbeat where there is no note" do
      let(:pitches) { ["C", "E", "G", "F", nil, "G", "E", "D", "C"] }
      let(:position) { HeadMusic::Content::Position.new(flow, "5:1:000") }
      let(:rhythmic_value) { :"thirty-second" }

      it { is_expected.to eq [] }
    end

    context "for a duration where there are multiple notes during the voice event" do
      let(:position) { HeadMusic::Content::Position.new(flow, "4:3:000") }
      let(:rhythmic_value) { :breve }

      specify do
        expect(notes_during.map(&:to_s)).to eq ["whole F4 at 4:1:000", "whole A4 at 5:1:000", "whole G4 at 6:1:000"]
      end
    end
  end

  describe "bar numbers" do
    context "when the voice is empty" do
      its(:earliest_bar_number) { is_expected.to eq 1 }
      its(:latest_bar_number) { is_expected.to eq 1 }
    end

    context "when the voice holds only rests" do
      before do
        voice.place("3:1", :whole)
        voice.place("4:1", :whole)
      end

      it "reports the bar of the first rest" do
        expect(voice.earliest_bar_number).to eq 3
      end

      it "reports the bar of the last rest" do
        expect(voice.latest_bar_number).to eq 4
      end

      it "sounds through the bar its last rest ends in, not the bar after" do
        expect(voice.last_sounding_bar_number).to eq 4
      end
    end

    context "when the last note is tied across a barline" do
      before { voice.place("2:3", :whole, "C4") }

      its(:last_sounding_bar_number) { is_expected.to eq 3 }
    end
  end

  describe "#first_gap" do
    subject(:first_gap) { voice.first_gap }

    context "when the voice has no voice events" do
      it { is_expected.to be_nil }
    end

    context "when the voice events are contiguous" do
      subject(:first_gap) { parsed_voice.first_gap }

      let(:parsed_flow) do
        HeadMusic::Notation::ABC.parse(<<~ABC)
          X:1
          T:Contiguous
          M:4/4
          L:1/4
          K:C
          C D E F | G A B c |
        ABC
      end
      let(:parsed_voice) { parsed_flow.voices.first }

      it { is_expected.to be_nil }
    end

    context "when a chord fills its beat in an otherwise contiguous voice" do
      before do
        voice.place("1:1", :quarter, "C4")
        voice.place("1:2", :quarter, %w[E4 G4 C5])
        voice.place("1:3", :half, "C5")
      end

      it { is_expected.to be_nil }
    end

    context "when there is a gap between two voice events" do
      before do
        voice.place("1:1", :quarter, "C4")
        voice.place("2:1", :quarter, "D4")
      end

      it "returns the expected position and the voice event found after the gap" do
        expected_position = HeadMusic::Content::Position.new(flow, "1:2:0")
        found_voice_event = voice.voice_events.last
        expect(first_gap).to eq [expected_position, found_voice_event]
      end
    end

    context "when the first voice event does not start its bar" do
      before do
        voice.place("2:2:480", :quarter, "D4")
      end

      it "returns the start of the bar and the first voice event" do
        expected_position = HeadMusic::Content::Position.new(flow, "2:1:0")
        expect(first_gap).to eq [expected_position, voice.voice_events.first]
      end
    end
  end

  describe "#to_h" do
    context "with voice events" do
      let(:expected_hash) do
        {
          "role" => nil,
          "voice_events" => [
            {"position" => "1:1:000", "rhythmic_value" => "quarter", "sounds" => ["C4"]},
            {"position" => "1:2:000", "rhythmic_value" => "quarter", "sounds" => []}
          ]
        }
      end

      before do
        voice.place("1:1", :quarter, "C4")
        voice.place("1:2", :quarter)
      end

      it "serializes the voice events in order" do
        expect(voice.to_h).to eq expected_hash
      end
    end

    context "when the role is a string" do
      subject(:voice) { described_class.new(flow: flow, role: "melody") }

      it "serializes the role" do
        expect(voice.to_h["role"]).to eq "melody"
      end
    end

    context "when the role is a symbol" do
      subject(:voice) { described_class.new(flow: flow, role: :melody) }

      it "serializes the role as a string" do
        expect(voice.to_h["role"]).to eq "melody"
      end
    end

    context "when the role is nil" do
      it "serializes the role as nil" do
        expect(voice.to_h["role"]).to be_nil
      end
    end
  end

  # Voice#place binary-searches over Position#<=>, so a comparator that is not
  # a total order does not raise -- it returns the wrong voice event, and the
  # music is quietly wrong. A meter change is where a comparator that reasons
  # about elapsed time rather than coordinates comes apart, so notes are placed
  # across one here and both the ordering and the lookup are asserted.
  describe "placing notes across a meter change" do
    subject(:voice) { flow.add_voice }

    let(:flow) do
      HeadMusic::Content::Flow.new(meter: "4/4").tap { |flow| flow.change_meter(3, "3/4") }
    end

    let(:codes) { ["1:1", "1:3", "2:1", "2:3", "3:1", "3:2", "3:3", "4:1", "4:2"] }

    before { codes.each { |code| voice.place(code, :quarter, "C4") } }

    it "keeps the voice events in ascending position order" do
      positions = voice.voice_events.map(&:position)
      expect(positions).to eq positions.sort
    end

    it "places every note rather than merging any of them" do
      expect(voice.voice_events.map { |voice_event| voice_event.position.code })
        .to eq codes.map { |code| flow.position(code).code }
    end

    # place looks for an existing voice event with a binary search before it
    # inserts, so replacing every note is the lookup exercised at every
    # position on both sides of the change.
    it "finds each existing voice event again rather than duplicating it" do
      codes.each { |code| voice.place(code, :quarter, "D4") }
      expect(voice.voice_events.length).to eq codes.length
    end

    it "merges into the voice event it found" do
      voice.place("3:2", :quarter, "D4")
      expect(voice.note_at(flow.position("3:2")).pitch.to_s).to eq "D4"
    end

    it "reports the meter change to the positions after it" do
      expect(flow.position("3:1").meter.to_s).to eq "3/4"
    end
  end

  # The epic's central requirement: a voice belongs to a part and *has* a staff
  # at any given moment, so a piano voice can start in the bass staff and cross
  # into the treble without leaving its part.
  describe "crossing between staves" do
    subject(:left_hand) { piano.add_voice(role: "left hand") }

    let(:flow) { HeadMusic::Content::Flow.new }
    let(:staff_system) { HeadMusic::Content::StaffSystem.grand_staff }
    let(:treble) { staff_system.staves.first }
    let(:bass) { staff_system.staves.last }
    let(:piano) { flow.add_part(instrument: "piano", staff_system: staff_system) }

    def clefs_through(bar_range)
      bar_range.map { |bar| left_hand.staff_at(bar).clef.to_s.split.first }
    end

    it "sits on the part's first staff until it says otherwise" do
      expect(left_hand.staff).to be treble
    end

    it "needs no assignments at all on a single-staff part" do
      expect(flow.add_part.add_voice.staff_assignments).to be_empty
    end

    # A crossing is one event. A left hand that rises for four bars and comes
    # back down is two of them, each authored where it happens.
    context "with a rise into the other staff and a return" do
      before do
        left_hand.cross_to(bass, from: 1)
        left_hand.cross_to(treble, from: 5)
        left_hand.cross_to(bass, from: 9)
      end

      it "reports a different staff on either side of each crossing" do
        expect(clefs_through(1..10))
          .to eq %w[bass bass bass bass treble treble treble treble bass bass]
      end

      it "records an event at each crossing" do
        expect(left_hand.staff_assignments.keys).to eq [1, 5, 9]
      end
    end

    # A single cross-staff note is a crossing and, a bar later, another. No
    # note-level case.
    it "crosses for a single bar with two events" do
      left_hand.cross_to(bass, from: 3)
      left_hand.cross_to(treble, from: 4)
      expect(clefs_through(2..4)).to eq %w[treble bass treble]
    end

    it "stays on the new staff for the rest of the flow" do
      left_hand.cross_to(bass, from: 3)
      expect(clefs_through(2..99).uniq).to eq %w[treble bass]
    end

    # Nothing to overlap: a later crossing at a bar already crossed in simply
    # replaces it, and crossings in other bars are untouched.
    it "lets a later crossing replace an earlier one in the same bar" do
      left_hand.cross_to(bass, from: 3)
      left_hand.cross_to(bass, from: 7)
      left_hand.cross_to(treble, from: 3)
      expect([left_hand.staff_assignments.keys, clefs_through(2..8)]).to eq [[3, 7], %w[treble treble treble treble treble bass bass]]
    end

    it "refuses a staff the part does not have" do
      expect { left_hand.cross_to(HeadMusic::Content::Staff.new(clef: :alto_clef), from: 3) }
        .to raise_error ArgumentError, /not in the part's staff system/
    end
  end
end
