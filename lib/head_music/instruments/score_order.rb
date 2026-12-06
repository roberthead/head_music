module HeadMusic::Instruments; end

class HeadMusic::Instruments::ScoreOrder
  include HeadMusic::Named

  SCORE_ORDERS = YAML.load_file(File.expand_path("score_orders.yml", __dir__)).freeze

  DEFAULT_ENSEMBLE_TYPE_KEY = :orchestral

  attr_reader :ensemble_type_key, :sections

  def self.get(ensemble_type)
    @instances ||= {}
    key = HeadMusic::Utilities::HashKey.for(ensemble_type)
    return unless SCORE_ORDERS.key?(key.to_s)

    @instances[key] ||= new(key)
  end

  def self.in_orchestral_order(instruments)
    get(:orchestral).order(instruments)
  end

  def self.in_band_order(instruments)
    get(:band).order(instruments)
  end

  def order(instruments)
    known, unknown = normalize_inputs(instruments).partition { |instrument| find_entry(instrument) }
    known.sort_by { |instrument| sort_key(instrument) } + unknown.sort_by(&:to_s)
  end

  # Where the instrument sits in the score, counting from the top, or nil where
  # this order does not know it.
  def position_of(instrument)
    entry_for(instrument)&.fetch(:position)
  end

  # Which section the instrument belongs to -- what a score brackets together.
  # Nil where this order does not know the instrument.
  def section_key_of(instrument)
    entry_for(instrument)&.fetch(:section_key)
  end

  # The same instruments as #order, split into their sections. Instruments this
  # order does not know come last, under a nil section key.
  def group(instruments)
    # slice_when rather than chunk, which drops the nil-keyed run that the
    # unknown instruments belong to.
    order(instruments)
      .slice_when { |one, other| section_key_of(one) != section_key_of(other) }
      .map { |members| [section_key_of(members.first), members] }
  end

  private_class_method :new

  private

  def initialize(ensemble_type_key = DEFAULT_ENSEMBLE_TYPE_KEY)
    @ensemble_type_key = ensemble_type_key.to_sym
    data = SCORE_ORDERS[ensemble_type_key.to_s]

    @sections = data["sections"] || []
    self.name = data["name"] || ensemble_type_key.to_s.tr("_", " ").capitalize
  end

  # Nil, blank, and unrecognized names have no instrument, so they drop out.
  def normalize_inputs(instruments)
    instruments.filter_map { |input| normalize_to_instrument(input) }
  end

  # Within one position, the higher-sounding instrument comes first.
  def sort_key(instrument)
    [find_entry(instrument)[:position], -(instrument.default_sounding_transposition || 0)]
  end

  def entry_for(instrument)
    normalized = normalize_to_instrument(instrument)
    normalized && find_entry(normalized)
  end

  def normalize_to_instrument(input)
    return input if input.respond_to?(:name_key) && input.respond_to?(:family_key)

    HeadMusic::Instruments::Instrument.get(input)
  end

  # One index behind both the ordering and the grouping, so the two cannot
  # disagree about where an instrument belongs.
  def section_index
    @section_index ||= build_section_index
  end

  # A key listed twice -- two trumpets in a quintet -- keeps the last position,
  # which is where the section still ends.
  def build_section_index
    index = {}
    position = 0

    sections.each do |section|
      section_key = section["section_key"]&.to_sym
      instruments = section["instruments"] || []
      instruments.each do |instrument_key|
        index[instrument_key.to_s] = {position: position, section_key: section_key}
        position += 1
      end
    end

    index
  end

  # By the instrument's own key, then its family's where the key names the
  # family, then its name. An entry is a Hash, so nil means "absent".
  def find_entry(instrument)
    name_key = instrument.name_key.to_s
    family_key = instrument.family_key.to_s
    section_index[name_key] ||
      (name_key.include?(family_key) && section_index[family_key]) ||
      section_index[HeadMusic::Utilities::Case.to_snake_case(instrument.name)]
  end
end
