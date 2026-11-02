class Tenant < ApplicationRecord
  has_many :patients, dependent: :restrict_with_exception
  has_many :providers, dependent: :restrict_with_exception
  has_many :lab_orders, dependent: :restrict_with_exception
  has_many :lab_results, dependent: :restrict_with_exception

  validates :name, presence: true
end
