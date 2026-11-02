class Provider < ApplicationRecord
  belongs_to :tenant
  has_many :lab_results, dependent: :restrict_with_exception
  has_many :provider_review_tasks, dependent: :restrict_with_exception

  validates :npi, uniqueness: { scope: :tenant_id }, allow_blank: true
  validates :first_name, :last_name, presence: true

  def name
    "#{first_name} #{last_name}"
  end
end
