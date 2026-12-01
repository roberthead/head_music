# Module for guides
module HeadMusic::Style::Guides; end

# Reads a harmony guide's imitation: and sequence: options into the items
# they ask for. Each is a Hash of its guideline's settings, since offset:,
# kind:, and transposition: belong to both guidelines and could not sit side
# by side as keywords of the guide.
module HeadMusic::Style::Guides::ImitationAndSequence
  SETTING_NAMES = {
    imitation: HeadMusic::Style::Guidelines::ImitativeOpening::SETTING_NAMES,
    sequence: [*HeadMusic::Style::Guidelines::SequentialPassage::SETTING_NAMES, :limit].freeze
  }.freeze

  GUIDELINES = {
    imitation: HeadMusic::Style::Guidelines::ImitativeOpening,
    sequence: HeadMusic::Style::Guidelines::SequentialPassage
  }.freeze

  def with(**options)
    super(**options.to_h { |name, value| [name, SETTING_NAMES.key?(name) ? canonical(name, value) : value] })
  end

  private

  # Stored as the guideline reads them, in values that survive a JSON column,
  # and without the settings left at their defaults, so that equal settings
  # configure equal guides and {statements: 3} still finds a registered key.
  def canonical(name, value)
    settings = settings_for(name, value)
    return settings if settings.nil?

    guideline = GUIDELINES.fetch(name)
    read = guideline.settings(**settings.except(:limit)).to_h
    defaults = guideline.settings.to_h
    canonical = read.slice(*settings.keys).reject { |key, setting| setting == defaults[key] }
    canonical[:offset] = portable_offset(canonical[:offset]) if canonical.key?(:offset)
    canonical.merge(canonical_limit(settings, read[:statements]))
  end

  # A Rational would reach JSON as "1/2", which reads back as a half note.
  def portable_offset(offset)
    case offset
    when Rational then (offset.denominator == 1) ? offset.to_i : offset.to_f
    else offset.to_s
    end
  end

  def canonical_limit(settings, statements)
    return {} unless settings.key?(:limit)

    (settings[:limit] == default_limit(statements)) ? {} : settings.slice(:limit)
  end

  def default_limit(statements)
    [statements, HeadMusic::Style::Guidelines::AvoidOverlongSequences::DEFAULT_LIMIT].max
  end

  def imitative_opening(imitation)
    settings = settings_for(:imitation, imitation)
    settings && HeadMusic::Style::Guidelines::ImitativeOpening.with(**settings)
  end

  def sequential_passage(sequence)
    settings = settings_for(:sequence, sequence)
    settings && HeadMusic::Style::Guidelines::SequentialPassage.with(**settings.except(:limit))
  end

  # A guide that asks for more statements than Kennan's three allows as many.
  # limit: nil asks for no limit at all.
  def overlong_sequences(sequence)
    settings = settings_for(:sequence, sequence)
    return if settings.nil?

    guideline = HeadMusic::Style::Guidelines::AvoidOverlongSequences
    statements = HeadMusic::Style::Guidelines::SequentialPassage.settings(**settings.except(:limit)).statements
    limit = settings.fetch(:limit) { default_limit(statements) }
    return if limit.nil?

    if limit.is_a?(Integer) && limit < statements
      raise ArgumentError, "sequence: a limit of #{limit} is below the #{statements} statements asked for"
    end

    guideline.with(limit: limit)
  end

  # A guideline would let a key it does not know ride along unread, so a
  # misspelled setting or one under String keys would ask for nothing.
  def settings_for(name, value)
    return value if value.nil?
    raise ArgumentError, "#{name}: must be a Hash of settings, got #{value.inspect}" unless value.is_a?(Hash)

    allowed = SETTING_NAMES.fetch(name)
    unknown = value.keys.reject { |key| allowed.include?(key.to_s.to_sym) }
    raise ArgumentError, "#{name}: takes #{allowed.join(", ")}, and not #{unknown.map(&:inspect).join(", ")}" unless unknown.empty?

    value.each_with_object({}) do |(key, setting), settings|
      raise ArgumentError, "#{name}: gives #{key} as a String and as a Symbol" if settings.key?(key.to_sym)

      settings[key.to_sym] = setting
    end
  end
end
