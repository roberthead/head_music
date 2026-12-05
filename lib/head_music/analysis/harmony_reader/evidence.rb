class HeadMusic::Analysis::HarmonyReader
  # What each beat offers a chord: the weight of every pitch class sounding
  # in it, and its bass. A note weighs its share of the beat, more when it
  # sounds at the beat's start, more when it lasts the beat or is reached and
  # left by leap, less when it steps through. The bass is the lower voice's
  # alone, the lower voice being the one whose notes are lowest on average.
  class Evidence
    attr_reader :beats

    def initialize(beats)
      @beats = beats
    end

    # Twelve weights, by pitch class number; all zero in a silent beat.
    def weights(beat)
      raise NotImplementedError
    end

    # The lower voice's note sounding at the beat's start, or else its first
    # in the beat; nil when the lower voice is silent.
    def bass(beat)
      raise NotImplementedError
    end

    # The weight the bass lends a chord whose root it is, from 0 to 1.
    def bass_weight(beat)
      raise NotImplementedError
    end

    def lower_voice
      raise NotImplementedError
    end
  end
end
