tenant = Tenant.find_or_create_by!(name: "Demo Clinic")
patient = tenant.patients.find_or_create_by!(external_id: "P-1001") do |record|
  record.first_name = "Jane"
  record.last_name = "Doe"
  record.date_of_birth = Date.new(1985, 4, 12)
end
provider = tenant.providers.find_or_create_by!(npi: "1234567893") do |record|
  record.first_name = "Alan"
  record.last_name = "Grant"
end

puts "Tenant ID: #{tenant.id}"
puts "Patient external ID: #{patient.external_id}"
puts "Provider NPI: #{provider.npi}"
