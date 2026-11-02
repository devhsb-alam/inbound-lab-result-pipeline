class ProviderReviewTask < ApplicationRecord
  belongs_to :tenant
  belongs_to :provider
  belongs_to :lab_result

  enum :priority, { routine: 0, urgent: 1 }
  enum :status, { open: 0, completed: 1 }

  validates :title, presence: true
  validates :task_type, inclusion: { in: ["review_lab_result"] }
  validates :lab_result_id, uniqueness: { scope: :status, conditions: -> { where(status: 0) } }
  validate :provider_and_result_share_tenant

  private

  def provider_and_result_share_tenant
    if provider && provider.tenant_id != tenant_id
      errors.add(:provider, "must belong to the task tenant")
    end
    if lab_result && lab_result.tenant_id != tenant_id
      errors.add(:lab_result, "must belong to the task tenant")
    end
  end
end
