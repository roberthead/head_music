# NameRudiment is a module to be included in classes whose instances may be identified by name.
# Locale and LocalizedName, the value objects it builds names from, live in their own files.
module HeadMusic::Named
  delegate :to_s, to: :name

  # Adds .get_by_name to the including class.
  module ClassMethods
    def get_by_name(name)
      name = name.to_s
      @instances ||= {}
      key = HeadMusic::Utilities::HashKey.for(name)
      @instances.fetch(key) do
        instance = new(name)
        @instances[key] = instance if recognized?(instance)
        instance
      end
    end

    # A class whose lookups can fail says so here, so that a name matching
    # nothing is not kept.
    def recognized?(_instance)
      true
    end
  end

  def self.included(base)
    base.extend(ClassMethods)
  end

  # What each key is called in every locale, for recognizing a name given in
  # any language.
  def self.translations(keys, scope:)
    keys.product(I18n.config.available_locales).map do |key, locale_code|
      I18n.translate(key, scope: scope, locale: locale_code)
    end.uniq
  end

  attr_reader :name_key, :alias_name_keys

  def name=(name)
    ensure_localized_name(name: name)
  end

  def name(locale_code: Locale::DEFAULT_CODE)
    localized_name(locale_code: locale_code)&.name
  end

  def localized_name(locale_code: Locale::DEFAULT_CODE)
    locale = Locale.get(locale_code || Locale::DEFAULT_CODE)
    localized_name_in_matching_locale(locale) ||
      localized_name_in_locale_matching_language(locale) ||
      localized_name_in_default_locale ||
      localized_names.first
  end

  def ensure_localized_name(name:, locale_code: Locale::DEFAULT_CODE, abbreviation: nil)
    @localized_names ||= []
    @localized_names << LocalizedName.new(name: name, locale_code: locale_code, abbreviation: abbreviation)
    @localized_names.uniq!
  end

  # Returns an array of LocalizedName instances that are synonymous with the name.
  def localized_names
    @localized_names ||= []
  end

  private

  def localized_name_in_matching_locale(locale)
    localized_names.detect { |candidate| candidate.locale_code == locale.code }
  end

  def localized_name_in_locale_matching_language(locale)
    localized_names.detect { |candidate| candidate.language == locale.language }
  end

  def localized_name_in_default_locale
    localized_names.detect { |name| name.locale_code == Locale::DEFAULT_CODE }
  end
end
