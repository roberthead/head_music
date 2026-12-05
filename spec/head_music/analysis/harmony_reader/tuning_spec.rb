require "spec_helper"

describe HeadMusic::Analysis::HarmonyReader::TUNING do
  subject(:tuning) { described_class }

  it "holds every constant in one table that nothing can change" do
    expect(tuning).to be_frozen
    expect(tuning.values.grep_v(Numeric)).to all be_frozen
  end

  it "holds numbers, a cost for each rank, and a scale for each strength of beat" do
    expect(tuning.values.grep_v(Numeric)).to eq [tuning[:rank_costs], tuning[:root_change_scale]]
    expect([tuning[:rank_costs].length, tuning[:root_change_scale].keys]).to eq [4, [100, 80, 60]]
  end

  it "misses the fifth least, and the seventh so much that a seventh chord cannot do without it" do
    expect(tuning[:absent_fifth_cost]).to be < tuning[:absent_third_cost]
    expect(tuning[:absent_seventh_cost]).to be > 5
  end
end
