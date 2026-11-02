class ObservationValueBlueprint < Blueprinter::Base
  identifier :id
  fields :test_name, :loinc_code, :value, :unit, :reference_range, :abnormal_flag
end
