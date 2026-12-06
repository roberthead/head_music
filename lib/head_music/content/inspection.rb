# A module for musical content
module HeadMusic::Content; end

# Inspects as the class name and #to_s. The default would print the whole
# composition, since every voice event reaches its voice and every voice its
# flow.
module HeadMusic::Content::Inspection
  def inspect
    "#<#{self.class.name} #{self}>"
  end
end
