class PatientBlueprint < Blueprinter::Base
  identifier :id
  fields :external_id, :name
end
