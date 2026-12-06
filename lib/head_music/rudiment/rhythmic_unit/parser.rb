class HeadMusic::Rudiment::RhythmicUnit::Parser
  attr_reader :rhythmic_unit, :identifier

  RHYTHMIC_UNITS_DATA = HeadMusic::Rudiment::RhythmicUnit::RHYTHMIC_UNITS_DATA

  def self.units_by_normalized(key)
    RHYTHMIC_UNITS_DATA.each_with_object({}) do |unit, units|
      units[HeadMusic::Utilities::Case.to_snake_case(unit[key])] ||= unit if unit[key]
    end.freeze
  end

  UNITS_BY_AMERICAN_NAME = units_by_normalized("american_name")
  UNITS_BY_BRITISH_NAME = units_by_normalized("british_name")
  private_class_method :units_by_normalized

  TEMPO_SHORTHAND_PATTERN = RHYTHMIC_UNITS_DATA.map { |unit| unit["tempo_shorthand"] }.compact.uniq.sort_by { |s| -s.length }.join("|")

  def self.record_for(name)
    key = HeadMusic::Utilities::Case.to_snake_case(name)
    UNITS_BY_AMERICAN_NAME[key] || UNITS_BY_BRITISH_NAME[key]
  end

  def self.parse(identifier)
    return nil if identifier.nil? || identifier.to_s.strip.empty?
    new(identifier).parsed_name
  end

  def initialize(identifier)
    @identifier = identifier.to_s.strip
    parse
  end

  def parse
    @unit_data = from_american_name || from_british_name || from_tempo_shorthand || from_duration
    @rhythmic_unit = @unit_data ? HeadMusic::Rudiment::RhythmicUnit.get_by_name(@unit_data["american_name"]) : nil
  end

  # In the terms the identifier used, British or American.
  def parsed_name
    return nil unless @unit_data

    (from_british_name == @unit_data) ? @unit_data["british_name"] : @unit_data["american_name"]
  end

  def american_name
    # Always return the American name if a unit was found
    @unit_data&.fetch("american_name", nil)
  end

  def normalized_identifier
    @normalized_identifier ||= HeadMusic::Utilities::Case.to_snake_case(identifier)
  end

  def from_american_name
    UNITS_BY_AMERICAN_NAME[normalized_identifier]
  end

  def from_british_name
    UNITS_BY_BRITISH_NAME[normalized_identifier]
  end

  def from_tempo_shorthand
    # Handle shorthand with dots (e.g., "q." should match "q")
    clean_identifier = identifier.downcase.gsub(/\.*$/, "")
    RHYTHMIC_UNITS_DATA.find { |unit| unit["tempo_shorthand"]&.downcase == clean_identifier }
  end

  # A decimal as the data writes it ("0.25"), or a fraction ("1/4").
  def from_duration
    fraction = fraction_duration
    RHYTHMIC_UNITS_DATA.find do |unit|
      unit["duration"].to_s == identifier || (fraction && (fraction - unit["duration"]).abs < 0.0001)
    end
  end

  private

  def fraction_duration
    return nil unless identifier.match?(%r{^\d+/\d+$})

    numerator, denominator = identifier.split("/").map(&:to_f)
    numerator / denominator
  end
end
