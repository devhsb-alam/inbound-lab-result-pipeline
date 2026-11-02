module Api
  module V1
    class LabResultsController < ApplicationController
      def create
        result = InboundLabResult::Process.call(
          tenant: tenant,
          attributes: lab_result_params.to_h.deep_symbolize_keys
        )

        render json: { data: LabResultBlueprint.render_as_hash(result), error: nil }, status: :created
      end

      private

      def tenant
        Tenant.find(
          raw_payload["business_entity_id"] ||
          request.headers.fetch("X-Tenant-ID")
        )
      end

      def lab_result_params
        payload = raw_payload["lab_result"] || raw_payload["data"] || raw_payload
        raw = payload.deep_symbolize_keys

        {
          business_entity_id: raw[:business_entity_id],
          vendor: raw[:vendor],
          correlation_id: raw[:correlation_id],
          test_number: raw[:test_number],
          resulted_at: raw[:resulted_at],
          patient: raw[:patient],
          provider: raw[:provider],
          observations: raw[:observations]
        }.compact
      end

      def raw_payload
        @raw_payload ||= JSON.parse(request.raw_post)
      end
    end
  end
end
