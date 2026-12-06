module HeadMusic::Style; end

class HeadMusic::Style::Guideline
  # For a guideline that grades the best passage a finder reads against the
  # settings an exercise asks for. The including class builds those settings
  # with .settings from the options in SETTING_NAMES, and names the way it
  # failed with #violation, one of its VIOLATIONS.
  module SettingsMatch
    def self.included(base)
      base.extend(ClassMethods)
    end

    module ClassMethods
      def violation_keys(_config = {})
        self::VIOLATIONS.map { |violation| violation_key_for(violation) }
      end

      def template_values(_config) = {}
    end

    def violation_key
      self.class.violation_key_for(violation)
    end

    private

    def settings
      @settings ||= self.class.settings(**options.slice(*self.class::SETTING_NAMES))
    end
  end
end
