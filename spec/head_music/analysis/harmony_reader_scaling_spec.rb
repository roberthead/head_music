require "spec_helper"

# Reading runs in linear time: doubling the bars at most doubles the calls to
# the methods that find the notes, weigh them, score the chords, walk the
# path, and choose and name each beat's chord, and the calls the whole
# reading makes. It counts calls rather than timing them.
describe HeadMusic::Analysis::HarmonyReader do
  def counted
    {
      span: [described_class::Spans, :voice_event_at],
      steps_around: [described_class::Lines, :steps_around],
      weight: [described_class::Evidence, :weight],
      scores: [described_class::Candidates, :scores],
      score: [described_class::Fit, :score],
      advance: [described_class::ChordPath, :advance],
      reading: [described_class::Reading.singleton_class, :from],
      name: [described_class::Namer, :name]
    }
  end

  def measure(flow)
    counts = Hash.new(0)
    traces = counted.map do |name, (owner, method)|
      TracePoint.new(:call) { counts[name] += 1 }.tap { |trace| trace.enable(target: owner.instance_method(method)) }
    end
    harmonies = TracePoint.new(:call, :b_call, :c_call) { counts[:total] += 1 }.enable { described_class.new(flow).harmonies }
    [counts, harmonies]
  ensure
    traces&.each(&:disable)
  end

  def ratios(small, large)
    (counted.keys + [:total]).to_h { |name| [name, large[name].fdiv(small[name]).round(2)] }
  end

  # Reads once to load what is loaded on first use, then at N and 2N bars.
  def scaling(bars)
    measure(yield(bars))
    (small, _), (large, harmonies) = measure(yield(bars)), measure(yield(bars * 2))
    [ratios(small, large), harmonies, small]
  end

  def flow_for(upper, lower, bars)
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/16\nK:C\nV:upper\n#{upper * bars}\nV:lower\n#{lower * bars}\n")
  end

  def two_voices(bars)
    flow_for("cdef gfed cBAG ABcd|", "C4 E4 F4 G4|", bars)
  end

  def one_pitch_repeated(bars)
    flow_for("cccc cccc cccc cccc|", "C4 C4 C4 C4|", bars)
  end

  def a_note_held_throughout(bars)
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/16\nK:C\nV:upper\n#{"cdef gfed cBAG ABcd|" * bars}\nV:lower\n#{(["C16"] * bars).join("-|")}|\n")
  end

  def a_key_for_each_pair_of_bars(bars)
    flow_for("cegc' c'gec ^fad'^f d'af^d|gbd'g' g'd'bg _beg_b gec'_b|", "C8 D8|G,8 C8|", bars / 2)
  end

  {
    "N bars of two voices" => :two_voices,
    "N bars of one pitch repeated" => :one_pitch_repeated,
    "a note held for N bars" => :a_note_held_throughout,
    "N bars that keep changing key" => :a_key_for_each_pair_of_bars
  }.each do |shape, generator|
    it "reads #{shape} in linear time" do
      ratios, harmonies, small = scaling(16) { |count| send(generator, count) }
      expect(ratios.values).to all(be <= 2.2), ratios.inspect
      expect(small.values_at(:scores, :reading)).to eq [64, 64]
      expect(harmonies.length).to eq 128
    end
  end
end
