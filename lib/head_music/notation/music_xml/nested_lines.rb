# A namespace for MusicXML-notation rendering helpers
module HeadMusic::Notation::MusicXML
  # Indents the lines the writers build, so that no writer states how deep it
  # is written: the lines of an Array nested among them are one level deeper,
  # as an element's children are, and a nil or false line is left out.
  module NestedLines
    module_function

    def indent(lines, depth = 0)
      lines.flat_map do |line|
        case line
        when Array then indent(line, depth + 1)
        when nil, false then []
        else ["#{HeadMusic::Notation::XmlText::INDENT * depth}#{line}"]
        end
      end
    end
  end
end
