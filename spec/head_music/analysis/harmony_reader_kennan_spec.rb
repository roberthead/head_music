require "spec_helper"

# Kent Kennan, Counterpoint: Based on Eighteenth-Century Practice, 3rd ed.:
# every example that prints an analysis of two voices, from spec/support/
# kennan_examples.rb, which says how his numerals are written there.
#
# Rebuilt with these liberties:
# - Ornaments and grace notes are left out.
# - A pickup is padded with rests, and where he prints no meter (Ch. 3
#   Exx. 11, 12d-f, 13; Ch. 4 Ex. 13; Ch. 5 Exx. 11, 12, 14; Ch. 6 Exx. 15,
#   24) the beat is taken from the spacing of his numerals.
# - The closing chords of Ch. 3 Ex. 16a (p. 28) are reduced to their outer
#   notes.
# - Ch. 3 Ex. 22 (p. 32) prints key letters, "B♭ ——" and "d ——", read here
#   as the tonic chord held.
#
# Left out: Ch. 4 Ex. 19 (Scarlatti, K. 377, p. 47) prints no numerals, so
# it is only rebuilt; the examples in three or more voices; and the examples
# that mark nonharmonic tones without naming a chord.
describe HeadMusic::Analysis::HarmonyReader do
  KennanExamples::ALL.each do |example|
    context "with Kennan's #{example.title}" do
      let(:reading) { KennanExamples::Reading.new(example) }

      it "rebuilds both voices to the same length" do
        expect(reading.voice_lengths.uniq.length).to eq 1
      end

      it "names each chord as he does, or the difference is named" do
        expect(reading.unnamed_chords).to eq []
      end

      it "still reads each named difference as recorded" do
        expect(reading.stale_differences).to eq []
      end

      if example.circles?
        it "takes each circled note for a nonharmonic tone and every other note for a chord tone" do
          expect(reading.unnamed_tones).to eq []
        end
      end
    end
  end

  context "with Kennan's #{KennanExamples::SCARLATTI_K377.title}" do
    let(:reading) { KennanExamples::Reading.new(KennanExamples::SCARLATTI_K377) }

    it "reads every beat without raising" do
      expect { reading.rows }.not_to raise_error
    end

    it "rebuilds both voices to the same length" do
      expect(reading.voice_lengths.uniq.length).to eq 1
    end
  end
end
