module HeadMusic::Notation::MEI
  # A class the writer builds with .new(plan), as RenderPlan#source builds
  # each registered extension once per plan, reading the flow and the ids
  # through its plan.
  class PlanSource
    def initialize(plan)
      @plan = plan
    end

    private

    attr_reader :plan

    def ids
      plan.ids
    end

    def flow
      plan.flow
    end
  end
end
