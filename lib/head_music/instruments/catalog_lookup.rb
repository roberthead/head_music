module HeadMusic::Instruments; end

# Shared lookup of a catalog record by key or by a localized (translated) name.
# Including classes provide #catalog, a Hash of name_key => record whose keys
# match the I18n keys under "head_music.instruments".
module HeadMusic::Instruments::CatalogLookup
  private

  # The record for a name given as a key or a localized name, with its own
  # name_key merged in; nil when neither matches.
  def record_for_name(name)
    record_for_key(HeadMusic::Utilities::HashKey.for(name)) || record_for_key(key_for_name(name))
  end

  def record_for_key(key)
    catalog[key.to_s]&.merge("name_key" => key.to_s)
  end

  def key_for_name(name)
    catalog.each do |key, _data|
      I18n.config.available_locales.each do |locale|
        translation = I18n.t("head_music.instruments.#{key}", locale: locale)
        return key if translation.downcase == name.downcase
      end
    end
    nil
  end
end
