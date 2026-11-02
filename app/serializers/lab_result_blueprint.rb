class LabResultBlueprint < Blueprinter::Base
  identifier :id
  fields :correlation_id, :resulted_at, :created_at

  association :observation_values, blueprint: ObservationValueBlueprint

  association :patient, blueprint: PatientBlueprint
  association :provider, blueprint: ProviderBlueprint
  association :provider_review_task, blueprint: ProviderReviewTaskBlueprint
end
