class LabOrder < ApplicationRecord
  belongs_to :tenant
  belongs_to :patient
  belongs_to :provider
  has_many :lab_results, dependent: :nullify

  enum :status, { pending: 0, response_received: 1 }

  validates :test_number, presence: true, uniqueness: { scope: :tenant_id }
end
