class HeadMusic::Analysis::HarmonyReader
  # What each beat offers a chord: the weight of every pitch class sounding
  # in it, and its bass. A note weighs its share of the beat, more when it
  # sounds at the beat's start, more when it lasts the beat or is reached and
  # left by leap, less when it steps through. A suspended note weighs as the
  # note it resolves to, in the bass too. The bass is the lower voice's
  # alone: "the bottom voice in two-voice counterpoint tends to sound like a
  # real bass" (Kennan, p. 25).
  class Evidence
    attr_reader :beats, :lines

    delegate :lower_voice, to: :lines

    def initialize(beats)
      @beats = beats
      @lines = Lines.new(beats)
      @suspensions = Suspensions.new(beats, @lines)
      @weights = {}
    end

    def weights(beat)
      @weights[beat.index] ||= beats.notes_in(beat).each_with_object(Array.new(12, 0.0)) do |note, weights|
        weight = weight(note, beat)
        heard(note, beat).pitches.each { |pitch| weights[pitch.to_i % 12] += weight }
      end.freeze
    end

    def spellings(beat)
      beats.notes_in(beat).flat_map(&:pitches).map(&:spelling).uniq
    end

    def weight(note, beat)
      share(note, beat) * (on_the_beat?(note, beat) ? 1.0 : TUNING[:weight_begun_inside_the_beat]) * confidence(note, beat)
    end

    # The lower voice's first note in the beat, which is the one sounding at
    # the beat's start when there is one; nil when the lower voice is silent.
    # Given a chord, only its members count.
    def bass(beat, within: nil)
      notes = beats.notes_of(lower_voice, beat)
      within ? notes.find { |note| within.include?(floor(heard(note, beat))) } : notes.first
    end

    def bass_number(beat, within: nil)
      note = bass(beat, within: within)
      note && floor(heard(note, beat))
    end

    def bass_weight(beat)
      note = bass(beat)
      note ? [weight(note, beat) * TUNING[:bass_weight_scale], 1.0].min : 0.0
    end

    private

    # The note a note counts as in a beat: a suspension's resolution, or itself.
    def heard(note, beat) = @suspensions.resolution(note, beat) || note

    def floor(note) = note.pitches.min.to_i % 12

    def on_the_beat?(note, beat) = beats.onset_of(note) <= beat.onset

    def share(note, beat)
      sounding = [beats.finish_of(note), beat.finish].min - [beats.onset_of(note), beat.onset].max
      (sounding / beat.length).to_f
    end

    # How surely a note is a chord tone, from how its line reaches and leaves it.
    def confidence(note, beat)
      return 1.0 if beats.finish_of(note) - beats.onset_of(note) >= beat.length

      case lines.steps_around(note)
      when 0 then 1.0
      when 1 then TUNING[:weight_stepped_on_one_side]
      else TUNING[on_the_beat?(note, beat) ? :weight_stepped_through_on_the_beat : :weight_stepped_through_inside_the_beat]
      end
    end
  end
end
