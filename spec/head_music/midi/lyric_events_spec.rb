require "spec_helper"

describe HeadMusic::MIDI::LyricEvents do
  subject(:lyric_events) { described_class.new(flow) }

  let(:flow) { HeadMusic::Content::Flow.new(name: "Lyrics") }
  let(:part) { flow.add_part }
  let(:upper) { part.add_voice }
  let(:lower) { part.add_voice }

  def texts(pass = 1, of: part)
    lyric_events.texts_in(of, 1, pass)
  end

  it "sings the syllable at its offset into the bar" do
    upper.place("1:1", :half, "C5").sing("Glo")
    upper.place("1:3", :half, "D5").sing("ri")
    expect(texts).to eq [[0, "Glo"], [Rational(1, 2), "ri"]]
  end

  it "appends a hyphen when the word continues" do
    upper.place("1:1", :whole, "C5").sing("Glo", hyphen_after: true)
    expect(texts).to eq [[0, "Glo-"]]
  end

  it "sings nothing for a note with no syllable" do
    upper.place("1:1", :whole, "C5")
    expect(texts).to be_empty
  end

  it "sings nothing for a held note of a melisma" do
    upper.place("1:1", :half, "C5").sing("Glo")
    upper.place("1:3", :half, "D5").extend_syllable
    expect(texts).to eq [[0, "Glo"]]
  end

  it "sings nothing in a bar where the part has no notes" do
    upper.place("1:1", :whole, "C5").sing("Glo")
    expect(lyric_events.texts_in(part, 2, 1)).to be_empty
  end

  describe "verses by pass" do
    before do
      upper.place("1:1", :half, "C5").sing("one").sing("two", verse: 2)
      upper.place("1:3", :half, "D5").sing("three")
    end

    it "sings verse n on pass n, and nothing for a note that lacks the verse" do
      expect(texts(2)).to eq [[0, "two"]]
    end

    it "sings verse 1 on a pass with no verse of its own" do
      expect(texts(3)).to eq [[0, "one"], [Rational(1, 2), "three"]]
    end
  end

  context "with two voices of a part singing at one onset" do
    let(:low) { lower.place("1:1", :whole, "C4").sing("Ky") }

    before do
      upper.place("1:1", :whole, "C5").sing("Glo")
      low
    end

    it "sings the first voice's syllable only" do
      expect(texts).to eq [[0, "Glo"]]
    end

    it "lets the later voice sing where the first voice has no syllable for the verse" do
      low.sing("e", verse: 2)
      expect(texts(2)).to eq [[0, "e"]]
    end
  end

  it "lets voices of different parts sing at one onset" do
    upper.place("1:1", :whole, "C5").sing("Glo")
    other = flow.add_part
    other.add_voice.place("1:1", :whole, "C4").sing("Ky")
    expect([texts, texts(of: other)]).to eq [[[0, "Glo"]], [[0, "Ky"]]]
  end
end
