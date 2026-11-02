class Patient < ApplicationRecord
  belongs_to :tenant
  has_many :lab_results, dependent: :restrict_with_exception

  validates :external_id, uniqueness: { scope: :tenant_id }, allow_blank: true
  validates :first_name, :last_name, :date_of_birth, presence: true

  def name
    "#{first_name} #{last_name}"
  end
end
