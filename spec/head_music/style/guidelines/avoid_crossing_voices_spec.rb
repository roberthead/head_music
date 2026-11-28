require "spec_helper"

describe HeadMusic::Style::Guidelines::AvoidCrossingVoices do
  subject(:assessment) { assess(described_class, counterpoint) }

  let(:flow) { HeadMusic::Content::Flow.new(key_signature: "D dorian") }
  let(:cantus_firmus) { flow.add_voice(role: :cantus_firmus) }
  let(:counterpoint) { flow.add_voice(role: :counterpoint) }

  it { expect(violation_text(described_class)).not_to be_empty }

  context "when the counterpoint is the high voice" do
    before do
      cantus_firmus_pitches.each.with_index(1) do |pitch, bar|
        cantus_firmus.place("#{bar}:1", :whole, pitch)
      end
      counterpoint_pitches.each.with_index(1) do |pitch, bar|
        counterpoint.place("#{bar}:1", :whole, pitch)
      end
    end

    context "and the voices do not cross or overlap" do
      let(:cantus_firmus_pitches) { %w[C D E F G F E D C] }
      let(:counterpoint_pitches) { %w[C5 B G A B A G B C5] }

      it { is_expected.to be_adherent }
    end

    context "and the voices cross" do
      let(:cantus_firmus_pitches) { %w[C D E D G F E D C] }
      let(:counterpoint_pitches) { %w[C5 B G F E A G B C5] }

      its(:fitness) { is_expected.to be < 1 }
    end

    context "and the voices start crossed but mostly sit in order" do
      let(:cantus_firmus_pitches) { %w[C D E F G F E D C] }
      let(:counterpoint_pitches) { %w[A3 B3 G A B A G B C5] }

      it "marks only the bars where the counterpoint is below" do
        expect(assessment.marks.map { |mark| mark.start_position.bar_number }).to eq [1, 2]
      end
    end
  end

  # Recorded verdicts. Crossing "is a legitimate and valuable compositional
  # technique", but "it is best at this stage to exclude crossings and leave
  # the relative positions of the voices constant throughout the exercise"
  # (Salzer and Schachter, p. 19). Four published upper counterpoints dip
  # under the cantus firmus all the same, three of them at its peak.
  context "with a crossing in a published line" do
    def crossings(voice)
      assess(described_class, voice).marks.map(&:code)
    end

    it "marks figure 82, whose D4 and E4 lie under F4 in bar 2" do
      expect(crossings(fux_fifth_species_example("82").counterpoint_voice)).to eq ["2:1:000 to 3:1:000", "2:1:000 to 3:1:000"]
    end

    it "marks figure 84a, whose F4 lies under A4 in bar 6" do
      expect(crossings(fux_fifth_species_example("84a").counterpoint_voice)).to eq ["6:1:000 to 7:1:000"]
    end

    it "marks Mozart's exercise, Example 5-21g, whose F4 lies under A4 in bar 7" do
      expect(crossings(salzer_schachter_fifth_species_example("g").counterpoint_voice)).to eq ["7:1:000 to 8:1:000"]
    end

    it "marks Schenker's upper counterpoint, whose F4 lies under A4 in bar 7" do
      expect(crossings(schenker_fifth_species_examples.first.counterpoint_voice)).to eq ["7:1:000 to 8:1:000"]
    end
  end
end
