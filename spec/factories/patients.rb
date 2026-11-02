FactoryBot.define do
  factory :patient do
    tenant
    sequence(:external_id) { |n| "PAT-#{n}" }
    sequence(:first_name) { |n| "Patient#{n}" }
    last_name { "Example" }
    date_of_birth { Date.new(1985, 4, 12) }
  end
end
