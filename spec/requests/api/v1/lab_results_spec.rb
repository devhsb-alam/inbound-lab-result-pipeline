require "rails_helper"

RSpec.describe "POST /api/v1/lab_results", type: :request do
  let!(:tenant) { create(:tenant) }
  let!(:patient) { create(:patient, tenant: tenant, external_id: "EXT-1") }
  let!(:provider) { create(:provider, tenant: tenant, npi: "1234567890") }
  let(:payload) do
    {
      lab_result: {
        correlation_id: "CID-1",
        resulted_at: "2026-01-15T14:47:00Z",
        patient: { external_id: patient.external_id },
        provider: { npi: provider.npi },
        observations: [{ test_name: "Glucose", value: "210", abnormal_flag: "HH" }]
      }
    }
  end

  it "creates a result and an urgent review task" do
    expect {
      post "/api/v1/lab_results", params: payload, headers: {
        "X-Tenant-ID" => tenant.id.to_s
      }, as: :json
    }.to change(LabResult, :count).by(1).and change(ProviderReviewTask, :count).by(1)

    expect(response).to have_http_status(:created)
    expect(JSON.parse(response.body).dig("data", "provider_review_task", "priority")).to eq("urgent")
  end

  it "accepts a direct JSON payload without a lab_result wrapper" do
    direct_payload = payload.fetch(:lab_result)

    post "/api/v1/lab_results", params: direct_payload, headers: {
      "X-Tenant-ID" => tenant.id.to_s
    }, as: :json
    expect(response).to have_http_status(:created)
  end
end
