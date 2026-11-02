require "rails_helper"

RSpec.describe InboundLabResult::Process do
  describe ".call" do
    let(:tenant) { build_stubbed(:tenant) }
    let(:patient) { build_stubbed(:patient, tenant: tenant) }
    let(:provider) { build_stubbed(:provider, tenant: tenant) }
    let(:lab_results) { instance_double(ActiveRecord::Associations::CollectionProxy) }
    let(:patient_lookup) { class_double(InboundLabResult::PatientLookup) }
    let(:provider_lookup) { class_double(InboundLabResult::ProviderLookup) }
    let(:task_creator) { class_double(InboundLabResult::TaskCreator) }
    let(:result) { build_stubbed(:lab_result, tenant: tenant, patient: patient, provider: provider) }
    let(:attributes) do
      {
        correlation_id: "CID-1",
        resulted_at: Time.current,
        patient: { external_id: patient.external_id },
        provider: { npi: provider.npi },
        observations: [{ test_name: "Potassium", value: "6.2", abnormal_flag: "HH" }]
      }
    end

    before do
      allow(tenant).to receive(:lab_results).and_return(lab_results)
      allow(patient_lookup).to receive(:call).and_return(patient)
      allow(provider_lookup).to receive(:call).and_return(provider)
      allow(lab_results).to receive(:create!).and_return(result)
      allow(result).to receive(:observation_values).and_return(
        instance_double(ActiveRecord::Associations::CollectionProxy, create!: true)
      )
      allow(task_creator).to receive(:call)
    end

    it "matches, persists, and creates a review task" do
      described_class.call(
        tenant: tenant,
        attributes: attributes,
        patient_lookup: patient_lookup,
        provider_lookup: provider_lookup,
        task_creator: task_creator
      )

      expect(patient_lookup).to have_received(:call).with(tenant: tenant, attributes: { external_id: patient.external_id })
      expect(provider_lookup).to have_received(:call).with(tenant: tenant, attributes: { npi: provider.npi })
      expect(lab_results).to have_received(:create!).with(
        hash_including(patient: patient, provider: provider, correlation_id: "CID-1")
      )
      expect(task_creator).to have_received(:call).with(tenant: tenant, provider: provider, lab_result: result)
    end
  end
end
