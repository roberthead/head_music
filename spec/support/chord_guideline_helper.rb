# Helpers for the guidelines that read a flow's chords.
module ChordGuidelineHelper
  # A flow of whole notes, its voices listed from the top down.
  def chord_flow(*voices, key: "C")
    lines = voices.each_with_index.map { |line, index| "V:#{index + 1}\n#{line}\n" }
    HeadMusic::Notation::ABC.parse("X:1\nM:4/4\nL:1/1\nK:#{key}\n#{lines.join}")
  end

  def chord_assessment(guideline, flow, **config)
    HeadMusic::Style::GuideItem.new(guideline, config).assess_flow(flow, :primary, voices: flow.voices)
  end

  # The pitches under each mark, in the order the mark lists them.
  def chord_marks(guideline, flow, **config)
    chord_assessment(guideline, flow, **config).marks.map { |mark| mark.voice_events.map { |note| note.pitch.to_s } }
  end

  # The bar each mark begins in.
  def chord_mark_bars(guideline, flow, **config)
    chord_assessment(guideline, flow, **config).marks.map { |mark| mark.start_position.bar_number }
  end

  def book_marks(guideline, label, **config)
    chord_marks(guideline, salzer_schachter_three_part_example(label), **config)
  end
end

RSpec.configure { |config| config.include ChordGuidelineHelper }
