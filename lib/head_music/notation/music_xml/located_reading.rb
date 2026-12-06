require_relative "xml_reading"

# A namespace for MusicXML-notation reading helpers
module HeadMusic::Notation::MusicXML
  # XmlReading for a reader of one element, which names where the element is
  # in every error it raises. An includer defines where.
  module LocatedReading
    include XmlReading

    private

    def text(element, child = nil)
      super(element, child, **where)
    end

    def attribute(element, name)
      super(element, name, **where)
    end

    def rational(text, label)
      super(text, label, **where)
    end

    def integer(text, label)
      super(text, label, **where)
    end
  end
end
