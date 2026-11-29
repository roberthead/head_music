# A module for musical analysis
module HeadMusic::Analysis; end

class HeadMusic::Analysis::Sequence
  # A voice that moves with a sequence, and the statements it moves under.
  Companion = Data.define(:voice, :statements)
end
