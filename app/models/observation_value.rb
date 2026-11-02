class ObservationValue < ApplicationRecord
  belongs_to :lab_result

  validates :test_name, :value, :abnormal_flag, presence: true
  validates :abnormal_flag, inclusion: { in: %w[N H L HH LL] }

  def abnormal?
    abnormal_flag != "N"
  end
end
