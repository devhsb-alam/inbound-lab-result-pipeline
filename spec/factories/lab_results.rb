FactoryBot.define do
  factory :lab_result do
    tenant
    patient { association :patient, tenant: tenant }
    provider { association :provider, tenant: tenant }
    sequence(:correlation_id) { |n| "CID-#{n}" }
    resulted_at { Time.current }
    after(:build) do |result|
      result.observation_values << build(:observation_value, lab_result: result)
    end
  end
end
