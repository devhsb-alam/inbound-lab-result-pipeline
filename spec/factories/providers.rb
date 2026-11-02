FactoryBot.define do
  factory :provider do
    tenant
    sequence(:npi) { |n| "10000000#{n}" }
    sequence(:first_name) { |n| "Provider#{n}" }
    last_name { "Example" }
  end
end
