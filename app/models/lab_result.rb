class LabResult < ApplicationRecord
  belongs_to :tenant
  belongs_to :patient
  belongs_to :provider
  belongs_to :lab_order, optional: true
  has_one :provider_review_task, dependent: :restrict_with_exception
  has_many :observation_values, dependent: :destroy

  validates :correlation_id, presence: true, uniqueness: { scope: :tenant_id }
  validates :resulted_at, presence: true
  validate :patient_and_provider_share_tenant

  private

  def patient_and_provider_share_tenant
    errors.add(:patient, "must belong to the result tenant") if patient && patient.tenant_id != tenant_id
    errors.add(:provider, "must belong to the result tenant") if provider && provider.tenant_id != tenant_id
  end
end
