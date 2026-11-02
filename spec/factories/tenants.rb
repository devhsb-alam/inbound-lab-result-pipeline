FactoryBot.define do
  factory :tenant do
    sequence(:name) { |n| "Clinic #{n}" }
  end
end
