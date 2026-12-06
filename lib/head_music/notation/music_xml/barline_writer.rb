# A namespace for MusicXML-notation rendering helpers
module HeadMusic::Notation::MusicXML
  # Renders a measure's <barline> elements: a left barline where a repeat or an
  # ending starts, and a right barline for a styled barline, the end of a
  # repeat or an ending, or the implied final barline of the last measure.
  class BarlineWriter
    BAR_STYLES = {
      regular: nil,
      double: "light-light",
      final: "light-heavy",
      dashed: "dashed",
      dotted: "dotted"
    }.freeze

    delegate :bar, :bar_numbers, to: :plan

    def initialize(plan)
      @plan = plan
    end

    def left_lines(bar_number)
      current = bar(bar_number)
      ending = current.plays_on_passes && ending_break?(bar(bar_number - 1), current) && ending_line(current, "start")
      return [] unless current.starts_repeat? || ending

      barline_lines("left", [
        current.starts_repeat? && bar_style_line("heavy-light"),
        ending,
        current.starts_repeat? && %(<repeat direction="forward"/>)
      ])
    end

    def right_lines(bar_number)
      current = bar(bar_number)
      style = bar_style(current, bar_number)
      children = [
        style && bar_style_line(style),
        current.plays_on_passes && ending_break?(current, bar(bar_number + 1)) && ending_line(current, current.ends_repeat? ? "stop" : "discontinue"),
        current.ends_repeat? && backward_repeat_line(current)
      ]
      return [] unless children.any?

      barline_lines("right", children)
    end

    private

    attr_reader :plan

    def bar_style(current, bar_number)
      return "light-heavy" if current.ends_repeat? || (current.barline == :regular && bar_number == bar_numbers.last)

      BAR_STYLES.fetch(current.barline)
    end

    # An ending begins or ends at the barline between two bars where either
    # is missing, a repeat ends, or the passes change.
    def ending_break?(earlier, later)
      earlier.nil? || later.nil? || earlier.ends_repeat? || earlier.plays_on_passes != later.plays_on_passes
    end

    def barline_lines(location, children)
      [%(<barline location="#{location}">), children, "</barline>"]
    end

    def bar_style_line(style)
      "<bar-style>#{style}</bar-style>"
    end

    def ending_line(current, type)
      number = current.plays_on_passes.join(", ")
      return %(<ending number="#{number}" type="#{type}"/>) unless type == "start"

      %(<ending number="#{number}" type="start">#{number}.</ending>)
    end

    def backward_repeat_line(current)
      plays = current.ends_repeat_after_num_plays
      times = (plays > 2) ? %( times="#{plays}") : ""
      %(<repeat direction="backward"#{times}/>)
    end
  end
end
