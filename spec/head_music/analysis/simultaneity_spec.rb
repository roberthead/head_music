require "spec_helper"

describe HeadMusic::Analysis::Simultaneity do
  def moments(flow)
    described_class.along(flow.voices)
  end

  def flow_of(*voices)
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:C\n" + voices.each_with_index.map { |line, index| "V:#{index + 1}\n#{line}\n" }.join)
  end

  def pitch_names(moment)
    moment.pitches.map(&:to_s)
  end

  describe ".along" do
    let(:example) { salzer_schachter_three_part_example("1-83") }

    it "reads one moment for each bar of a first-species exercise" do
      expect(moments(example).map { |moment| moment.position.bar_number }).to eq (1..9).to_a
    end

    it "lists the notes from the lowest up" do
      expect(pitch_names(moments(example).first)).to eq %w[C4 C4 E4]
    end

    it "lists them the same in whatever order the voices come" do
      reordered = salzer_schachter_three_part_example("1-83", order: [1, 2, 0])
      expect(moments(reordered).map { |moment| pitch_names(moment) }).to eq(moments(example).map { |moment| pitch_names(moment) })
    end

    it "finds a tied note in each bar it sounds through" do
      third, fourth = moments(example)[2..3]
      expect(third.top_note).to be(fourth.top_note)
    end

    it "reads a moment wherever any voice attacks" do
      flow = flow_of("e/2 f/2|g|]", "c|B|]", "C|G,|]")
      expect(moments(flow).map { |moment| pitch_names(moment) }).to eq [%w[C4 C5 E5], %w[C4 C5 F5], %w[G3 B4 G5]]
    end

    it "leaves a silent voice out of the moment" do
      flow = flow_of("e|f|]", "z|A|]", "C|D|]")
      expect(moments(flow).map { |moment| pitch_names(moment) }).to eq [%w[C4 E5], %w[D4 A4 F5]]
    end

    it "takes the voice that sounds lowest for the bass where two voices cross" do
      flow = flow_of("e|e|e|]", "G|A,|G|]", "C|C|C|]")
      middle = flow.voices[1]
      expect(moments(flow).map { |moment| moment.bass_note.voice.equal?(middle) }).to eq [false, true, false]
    end

    context "when counting what it asks of each voice" do
      let(:voices) { example.voices }

      before do
        voices.each do |voice|
          allow(voice).to receive(:notes).and_call_original
          allow(voice).to receive(:note_at).and_call_original
        end
        moments(example)
      end

      it "walks each voice once" do
        expect(voices).to all(have_received(:notes).once)
      end

      it "never searches a voice for a position" do
        voices.each { |voice| expect(voice).not_to have_received(:note_at) }
      end
    end
  end

  describe "two voices on one pitch" do
    def voice_names(moment)
      moment.voices.map { |voice| voice.role.to_s }
    end

    it "orders them by the chord before, where the last chord ends on a unison with the bass (Example 1-80b)" do
      [[0, 1, 2], [2, 1, 0]].each do |order|
        flow = salzer_schachter_three_part_example("1-80b", order: order, cantus_role: false)
        expect(voice_names(moments(flow).last)).to eq %w[bottom middle top]
      end
    end

    it "orders them by the chord before, where the upper voices close on a unison (Example 1-80d)" do
      [[0, 1, 2], [1, 0, 2]].each do |order|
        flow = salzer_schachter_three_part_example("1-80d", order: order, cantus_role: false)
        expect(voice_names(moments(flow).last)).to eq %w[bottom middle top]
      end
    end

    it "orders them by the chord after, where the exercise opens on a unison (Example 1-67a)" do
      [[0, 1, 2], [0, 2, 1]].each do |order|
        flow = salzer_schachter_three_part_example("1-67a", order: order)
        expect(voice_names(moments(flow).first)).to eq %w[bottom middle top]
      end
    end

    it "orders them by the chord before, where the chords before and after disagree" do
      [[0, 1, 2], [1, 0, 2]].each do |order|
        flow = flow_of(*["e|c|A|]", "c|c|e|]", "C|C|C|]"].values_at(*order))
        indexes = moments(flow)[1].voices.map { |voice| flow.voices.index(voice) }
        expect(indexes).to eq [2, 1, 0].map { |index| order.index(index) }
      end
    end

    it "keeps both notes of the unison" do
      opening = moments(salzer_schachter_three_part_example("1-67a")).first
      expect(opening.unisons.map { |pair| pair.map { |note| note.pitch.to_s } }).to eq [%w[C4 C4]]
    end
  end

  describe "a chord" do
    def chord(label, index = 0)
      moments(salzer_schachter_three_part_example(label))[index]
    end

    it "measures each upper note from the bass" do
      expect(chord("1-56").intervals_above_bass.map(&:shorthand)).to eq %w[m3 m6]
    end

    it "measures the upper notes from each other" do
      expect(chord("1-56").upper_intervals.map(&:shorthand)).to eq %w[P4]
    end

    it "measures the outer voices" do
      expect(chord("1-68b").outer_interval.shorthand).to eq "P12"
    end

    it "names its bass, inner, and top notes" do
      first = chord("1-83", 1)
      expect([first.bass_note, *first.inner_notes, first.top_note].map { |note| note.pitch.to_s }).to eq %w[B3 D4 G4]
    end

    it "finds the note of a voice" do
      flow = salzer_schachter_three_part_example("1-83")
      expect(moments(flow)[1].note_of(flow.voices.first).pitch.to_s).to eq "G4"
    end

    it "judges its sonority from the bass" do
      expect([chord("1-56"), chord("1-61")].map { |moment| moment.sonority.consonant? }).to eq [true, false]
    end

    it "is complete with three different tones" do
      expect([chord("1-52"), chord("1-64"), chord("1-63b", 4)].map(&:complete?)).to eq [true, false, false]
    end

    it "is tripled when every voice sounds one tone" do
      expect([chord("1-63a", 1), chord("1-64")].map(&:tripled?)).to eq [true, false]
    end

    it "names the interval an incomplete chord doubles a tone of" do
      labels = %w[1-64 1-65 1-66 1-52]
      expect(labels.map { |label| chord(label).parent_interval&.simple_number }).to eq [5, 3, 6, nil]
    end

    it "has no parent interval when its tone is tripled" do
      expect(chord("1-63a", 1).parent_interval).to be_nil
    end

    it "names the tones it doubles" do
      expect(chord("1-68b").doubled_spellings.map(&:to_s)).to eq %w[G]
    end
  end
end
