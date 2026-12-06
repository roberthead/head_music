require "spec_helper"

describe HeadMusic::Notation::MusicXML::NestedLines do
  describe ".indent" do
    it "indents a nested array's lines one level deeper than the lines around it" do
      lines = ["<note>", ["<pitch>", ["<step>C</step>"], "</pitch>", "<type>quarter</type>"], "</note>"]
      expect(described_class.indent(lines))
        .to eq ["<note>", "  <pitch>", "    <step>C</step>", "  </pitch>", "  <type>quarter</type>", "</note>"]
    end

    it "leaves out nil and false lines" do
      expect(described_class.indent(["<note>", [nil, "<rest/>", false], "</note>"])).to eq ["<note>", "  <rest/>", "</note>"]
    end

    it "starts at the depth given" do
      expect(described_class.indent(["<measure>"], 2)).to eq ["    <measure>"]
    end
  end
end
