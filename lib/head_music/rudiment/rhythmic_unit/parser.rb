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

  def parsed_name
    # Return the name format that was used in input
    return nil unless @unit_data

    # Check which type matched
    if from_british_name == @unit_data && @unit_data["british_name"]
      @unit_data["british_name"]
    else
      @unit_data["american_name"]
    end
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
    clean_identifier = identifier.downcase.strip.gsub(/\.*$/, "")
    RHYTHMIC_UNITS_DATA.find do |unit|
      unit["tempo_shorthand"] && unit["tempo_shorthand"].downcase == clean_identifier
    end
  end

  def from_duration
    RHYTHMIC_UNITS_DATA.find { |unit| duration_matches?(unit) }
  end

  private

  def duration_matches?(unit)
    # Match decimal duration (e.g., "0.25")
    return true if unit["duration"].to_s == identifier.strip

    # Match fraction notation (e.g., "1/4" = 0.25)
    duration = fraction_duration
    duration && (duration - unit["duration"]).abs < 0.0001
  end

  def fraction_duration
    return nil unless identifier.match?(%r{^\d+/\d+$})

    numerator, denominator = identifier.split("/").map(&:to_f)
    numerator / denominator
  end
end
