# Module for guides
module HeadMusic::Style::Guides; end

# A free diatonic melody targeting a specific contour. Configured rather than
# subclassed: ContourMelody.with(contour: :arch, minimum_melodic_intervals: 2).
#
# Deliberately not a subclass of DiatonicMelody, whose background is asked
# for by name below, so nothing is inherited by accident.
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

    HeadMusic::Style::Guides::DiatonicMelody.as_background(
      primary: [HeadMusic::Style::Guidelines::Contoured.with(contour)],
      gate: [motion_gate]
    )
  end
end
