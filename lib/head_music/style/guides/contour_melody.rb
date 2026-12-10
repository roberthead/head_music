# Module for guides
module HeadMusic::Style::Guides; end

# A free diatonic melody targeting a specific contour. Configured rather than
# subclassed: ContourMelody.with(contour: :arch, minimum_melodic_intervals: 2).
#
# Deliberately not a subclass of DiatonicMelody, whose lists are reached
# fully-qualified below, so nothing is inherited by accident.
class HeadMusic::Style::Guides::ContourMelody < HeadMusic::Style::Guides::SpeciesMelody
  # Eager, so an invalid contour raises at configuration time rather than at
  # analysis.
  def self.canonical_options(contour:, minimum_melodic_intervals: nil)
    {
      contour: HeadMusic::Style::Guidelines::Contoured.normalized_contour(contour),
      minimum_melodic_intervals: minimum_melodic_intervals
    }
  end
  private_class_method :canonical_options

  def self.unconfigured_message
    "#{name} requires configuration. " \
      "Use #{name}.with(contour: :arch, minimum_melodic_intervals: 2) " \
      'or HeadMusic::Style::Guide.get("arch_contour_melody").'
  end

  # The keyword signature is the declaration, and its arity is what .with
  # checks to decide the guide is configurable. Everything DiatonicMelody
  # teaches is background here; the contour is the lesson.
  def self.items_by_tier(contour:, minimum_melodic_intervals: nil)
    motion_gate =
      minimum_melodic_intervals &&
      HeadMusic::Style::Guidelines::MinimumMelodicIntervals.with(minimum_melodic_intervals)

    normalize(
      gate: [*HeadMusic::Style::Guides::DiatonicMelody.gate_items, motion_gate],
      primary: [HeadMusic::Style::Guidelines::Contoured.with(contour)],
      secondary: HeadMusic::Style::Guides::DiatonicMelody.primary_items
    )
  end
end
