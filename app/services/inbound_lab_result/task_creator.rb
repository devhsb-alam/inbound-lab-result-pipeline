module InboundLabResult
  class TaskCreator
    def self.call(tenant:, provider:, lab_result:)
      ProviderReviewTask.find_or_create_by!(tenant: tenant, provider: provider, lab_result: lab_result, status: :open) do |task|
        task.task_type = "review_lab_result"
        task.title = "Review lab result for #{lab_result.patient.name}"
        task.priority = lab_result.observation_values.any?(&:abnormal?) ? :urgent : :routine
      end
    end
  end
end
