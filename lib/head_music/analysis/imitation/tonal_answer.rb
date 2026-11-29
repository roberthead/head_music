# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::Imitation
  # An answer at the fifth that trades tonic and dominant instead of copying
  # the subject exactly. It follows at the fifth, and a step below that in two
  # places only: at its head, where the subject sounds the dominant and the
  # answer the tonic, and from wherever the subject has turned to the dominant
  # key, which the answer follows a fourth above to the end to come home.
  class TonalAnswer
    STEPS_PER_OCTAVE = 7
    FIFTH_ABOVE = 4
    LOWERED = %i[adjusted lowered].freeze
    DOMINANTS = %i[adjusted real_dominant].freeze

    def initialize(leader_notes, follower_notes, level:)
      @leader_notes = leader_notes
      @follower_notes = follower_notes
      @level = level
    end

    def tonal?
      return false unless @level % STEPS_PER_OCTAVE == FIFTH_ABOVE

      answers = pairs.map { |leader, follower| answer(leader, follower) }
      answers.all? && answers.any? { |answer| LOWERED.include?(answer) } && head_at_the_fifth?(answers)
    end

    private

    def pairs = @leader_notes.zip(@follower_notes)

    def answer(leader, follower)
      case leader.pitch.steps_to(follower.pitch) - @level
      when 0 then dominant?(leader) ? :real_dominant : :real
      when -1 then dominant?(leader) ? :adjusted : :lowered
      end
    end

    # Before the answer drops for good, only a dominant may be answered a step
    # low, and none after a dominant has been answered at the fifth.
    def head_at_the_fifth?(answers)
      tail = answers.reverse.take_while { |answer| LOWERED.include?(answer) }.length
      head = answers.first(answers.length - tail)
      dominants = head.select { |answer| DOMINANTS.include?(answer) }
      head.none?(:lowered) && dominants.drop_while { |answer| answer == :adjusted }.none?(:adjusted)
    end

    def dominant?(note)
      note.pitch.spelling.letter_name == dominant
    end

    def dominant
      @dominant ||= @leader_notes.first.voice.key_signature.spellings.fetch(FIFTH_ABOVE).letter_name
    end
  end
end
