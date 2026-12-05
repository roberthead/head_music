require "spec_helper"

# Judging essential intervals runs in linear time: doubling the bars at most
# doubles the calls the guard makes, however long one root is held. It counts
# calls rather than timing them.
describe HeadMusic::Style::Guideline::EssentialInterval do
  def counted
    %i[essential? root_heard? other_member? leapt_to_and_from? root number]
  end

  def measure(flow)
    counts = Hash.new(0)
    traces = counted.map do |name|
      TracePoint.new(:call) { counts[name] += 1 }.tap { |trace| trace.enable(target: described_class.instance_method(name)) }
    end
    assess(HeadMusic::Style::Guidelines::EighteenthCenturyDissonanceTreatment, flow.voices.first)
    counts
  ensure
    traces&.each(&:disable)
  end

  def flow_for(upper, lower, bars)
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/4\nK:C\nV:upper\n#{upper * bars}\nV:lower\n#{lower * bars}\n")
  end

  def scaling(upper, lower)
    small, large = [16, 32].map { |bars| measure(flow_for(upper, lower, bars)) }
    [small, small.to_h { |name, count| [name, large[name].fdiv(count).round(2)] }]
  end

  it "judges a fourth in each of N bars on one root in linear time" do
    small, ratios = scaling("e2 e c|", "C,2 C, G,|")
    expect(small.values_at(:essential?, :root_heard?)).to eq [32, 32]
    expect(ratios.values).to all(be <= 2.2), ratios.inspect
  end

  it "judges two sevenths in each of N pairs of bars in linear time" do
    small, ratios = scaling("d2 d/2 f/2 g/2 f/2|c4|", "G,2 B, F/2 G/2|C4|")
    expect(small.values_at(:essential?, :other_member?)).to eq [64, 64]
    expect(ratios.values).to all(be <= 2.2), ratios.inspect
  end
end
