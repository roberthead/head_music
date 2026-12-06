require_relative "xml_reading"

# A namespace for MusicXML-notation reading helpers
module HeadMusic::Notation::MusicXML
  # Where a <direction> or a <sound> written straight in a measure sounds:
  # at its cursor plus its <offset>, clamped to its bar. A <sound> has no
  # <offset>, and one read before any <divisions> moves nothing.
  module DirectionOnset
    module_function

    # Nil where the <offset> cannot be read, so the direction is skipped.
    def of(element, cursor, divisions, meter)
      text = XmlReading.text(element, "offset") if element.name == "direction"
      offset = (text && divisions) ? XmlReading.rational(text, "<offset>") / (4 * divisions) : 0
      (cursor + offset).clamp(0, bar_length(meter))
    rescue ParseError
      nil
    end

    # An onset at the end of the last bar is the final barline.
    def position(flow, bar_number, onset)
      if bar_number == flow.last_sounding_bar_number && onset >= bar_length(flow.meter_at(bar_number))
        return flow.final_barline_position
      end

      HeadMusic::Notation::BarSplitter.position_at(flow, bar_number, onset)
    end

    def bar_length(meter)
      Rational(meter.top_number, meter.bottom_number)
    end

    private_class_method :bar_length
  end
end
