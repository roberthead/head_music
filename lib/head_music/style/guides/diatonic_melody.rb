# Guidelines for a free diatonic melody (not bound to cantus firmus start/end constraints).
class HeadMusic::Style::Guides::DiatonicMelody < HeadMusic::Style::Guides::SpeciesMelody
  # Modern interpretation: major sixths are singable; sevenths are not.
  SINGABLE_INTERVALS = %w[P1 m2 M2 m3 M3 P4 P5 m6 M6 P8].freeze

  # Three notes is whether this is a melody; five is how long one ought to run.
  gate_items(*MELODIC_GATES)

  # except: matches the guideline rather than the entry. Subtracting the class
  # from the array worked only while the core held bare classes; against a
  # configured entry it would remove nothing and grade two conflicting rules.
  primary_items(*MELODIC_CORE, except: HeadMusic::Style::Guidelines::SingableIntervals)

  primary_items(
    HeadMusic::Style::Guidelines::SingableIntervals.with(
      ascending: SINGABLE_INTERVALS,
      descending: SINGABLE_INTERVALS
    ),
    HeadMusic::Style::Guidelines::ModerateDirectionChanges,
    HeadMusic::Style::Guidelines::PrepareOctaveLeaps,
    HeadMusic::Style::Guidelines::LargeLeaps.with(
      minimum: :perfect_fourth,
      recovery: %i[consonant_triad any_step repetition opposite_leap_within]
    ),
    HeadMusic::Style::Guidelines::MinimumNotes.with(5),
    HeadMusic::Style::Guidelines::MaximumNotes.with(32)
  )

  # Unconfigured, the tiers declared above. Configured, the guidelines named in
  # teaching: and the contour are what the guide teaches, and what it teaches
  # above becomes the background:
  #
  #   DiatonicMelody.with(teaching: [EndOnTonic, MinimumNotes.with(8)], contour: :arch)
  def self.items_by_tier(teaching: [], contour: nil)
    return super() if Array(teaching).empty? && contour.nil?

    contoured = HeadMusic::Style::Guidelines::Contoured
    motion = contour.nil? ? nil : contoured.minimum_melodic_intervals(contour)
    as_background(
      primary: [*teaching, contour.nil? ? nil : contoured.with(contour)],
      gate: [motion && HeadMusic::Style::Guidelines::MinimumMelodicIntervals.with(motion)]
    )
  end

  # A guideline among the primaries is left out of the background whatever its
  # setting there, so a lesson that asks for eight notes is not also graded on
  # this guide's five.
  def self.as_background(primary:, gate: [])
    taught = HeadMusic::Style::Guides::Tiers.wrap(primary)
    taught_guidelines = taught.map(&:guideline)

    normalize(
      gate: [*gate_items, *gate],
      primary: taught,
      secondary: primary_items.reject { |item| taught_guidelines.include?(item.guideline) }
    )
  end

  # Nothing asked for is nothing stored, so with(teaching: []) is with().
  def self.canonical_options(teaching: [], contour: nil)
    {
      teaching: taught_items(teaching),
      contour: contour.nil? ? nil : HeadMusic::Style::Guidelines::Contoured.normalized_contour(contour)
    }.reject { |_option, value| value.nil? || value == [] }
  end
  private_class_method :canonical_options

  def self.taught_items(teaching)
    Array(teaching).map do |entry|
      next HeadMusic::Style::GuideItem.wrap(entry) if guideline?(entry)

      raise ArgumentError, "#{name} teaches guidelines, not #{entry.inspect}"
    end
  end
  private_class_method :taught_items

  def self.guideline?(entry)
    entry.is_a?(HeadMusic::Style::GuideItem) || (entry.is_a?(Class) && entry < HeadMusic::Style::Guideline)
  end
  private_class_method :guideline?
end
