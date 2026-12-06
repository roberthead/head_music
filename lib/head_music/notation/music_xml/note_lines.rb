# A namespace for MusicXML-notation rendering helpers
module HeadMusic::Notation::MusicXML
  # The children of a <note> that the note and grace note writers both write.
  module NoteLines
    private

    # A <voice> or <staff>, omitted where there is no number to write.
    def number_line(tag, number)
      number && "<#{tag}>#{number}</#{tag}>"
    end

    # A <tie> is heard and a <tied> is drawn; each stops before it starts.
    def tie_lines(tag, ties)
      %i[stop start].filter_map { |type| %(<#{tag} type="#{type}"/>) if ties[type] }
    end

    def slur_line(type, number)
      %(<slur type="#{type}" number="#{number}"/>)
    end

    def marking_group_lines(tag, markings, element_for)
      return [] if markings.empty?

      ["<#{tag}>", markings.map { |marking| "<#{element_for.call(marking)}/>" }, "</#{tag}>"]
    end

    def notations_lines(lines)
      return [] if lines.empty?

      ["<notations>", lines, "</notations>"]
    end
  end
end
