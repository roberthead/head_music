# A module for musical instruments and their properties
module HeadMusic::Instruments; end

# Finds an instrument's catalog record by key, localized name, or alias.
# Wraps the instruments.yml data (a Hash of name_key => record) so an
# Instrument need not know how a raw record is located, only how to build
# itself from one.
class HeadMusic::Instruments::InstrumentCatalog
  include HeadMusic::Instruments::CatalogLookup

  def initialize(records)
    @records = records
  end

  # The record matching a name given as a key, a localized (translated) name,
  # or an alias, with its own name_key merged in; nil when nothing matches.
  def record_for(name)
    record_for_name(name) || record_for_alias(name)
  end

  private

  attr_reader :records

  # CatalogLookup hook: the hash its lookups search.
  def catalog
    records
  end

  def record_for_alias(name)
    alias_key = HeadMusic::Utilities::HashKey.for(name)
    name_key, = records.find do |_, data|
      data["alias_name_keys"]&.any? { |candidate| HeadMusic::Utilities::HashKey.for(candidate) == alias_key }
    end
    record_for_key(name_key)
  end
end
