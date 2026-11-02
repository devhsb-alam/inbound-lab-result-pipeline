FactoryBot.define do
  factory :observation_value do
    test_name { "Glucose" }
    value { "95" }
    unit { "mg/dL" }
    reference_range { "70-100" }
    abnormal_flag { "N" }
  end
end
