# Module for style guidelines.
module HeadMusic::Style::Guidelines; end

# Free species lets each voice keep one texture as long as it likes, but not
# both at once: two voices moving together in one species texture for long
# is a species exercise, not free counterpoint. Marks runs of more than
# `maximum_run:` bars (default 2, Salzer and Schachter's figure for one line,
# pp. 101-102) where both voices share a single-species texture.
class HeadMusic::Style::Guidelines::IndependentTextures < HeadMusic::Style::Guideline
  include HeadMusic::Style::Guideline::BarSpan

  scope :texture

  MAXIMUM_RUN = 2

  def marks
    return [] unless pair_sounds?

    long_runs.flatten.map { |bar_number| mark_pair_bar(bar_number) }
  end

  private

  def maximum_run
    options.fetch(:maximum_run) { self.class::MAXIMUM_RUN }
  end

  def long_runs
    shared_body_bar_numbers
      .chunk_while { |bar_number, next_bar_number| shared_texture(bar_number) == shared_texture(next_bar_number) }
      .select { |run| shared_texture(run.first) && run.length > maximum_run }
  end

  # Each voice's last bar is a whole note by another rule, so it is not counted.
  def shared_body_bar_numbers
    first = [voice, companion].map { |line| line.notes.first.position.bar_number }.max
    last = [voice, companion].map { |line| line.notes.last.position.bar_number }.min
    (first...last).to_a
  end

  def shared_texture(bar_number)
    texture = own_textures[bar_number]
    texture if own_textures.single_species?(bar_number) && companion_textures[bar_number] == texture
  end

  def mark_pair_bar(bar_number)
    bar_notes = [voice, companion].flat_map(&:notes).select { |note| note.position.bar_number == bar_number }
    return HeadMusic::Style::Mark.for_all(bar_notes) if bar_notes.any?

    HeadMusic::Style::Mark.new(downbeat_of(bar_number), downbeat_of(bar_number + 1))
  end

  def own_textures
    @own_textures ||= HeadMusic::Style::Guideline::BarTexture.new(voice)
  end

  def companion_textures
    @companion_textures ||= HeadMusic::Style::Guideline::BarTexture.new(companion)
  end
end
