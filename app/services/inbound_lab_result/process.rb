module InboundLabResult
  class Process
    def self.call(tenant:, attributes:, patient_lookup: PatientLookup,
                  provider_lookup: ProviderLookup, task_creator: TaskCreator)
      new(tenant, attributes, patient_lookup, provider_lookup, task_creator).call
    end

    def initialize(tenant, attributes, patient_lookup, provider_lookup, task_creator)
      @tenant = tenant
      @attributes = attributes
      @patient_lookup = patient_lookup
      @provider_lookup = provider_lookup
      @task_creator = task_creator
    end

    def call
      ActiveRecord::Base.transaction do
        patient = patient_lookup.call(tenant: tenant, attributes: required_attribute(:patient))
        provider = provider_lookup.call(tenant: tenant, attributes: required_attribute(:provider))
        order = tenant.lab_orders.find_by(test_number: attributes[:test_number]) if attributes[:test_number].present?
        order&.update!(status: :response_received)

        lab_result = tenant.lab_results.create!(
          attributes.slice(:correlation_id, :resulted_at).merge(
            patient: patient,
            provider: provider,
            lab_order: order
          )
        )
        required_attribute(:observations).each { |observation| lab_result.observation_values.create!(observation) }
        task_creator.call(tenant: tenant, provider: provider, lab_result: lab_result)
        lab_result
      end
    end

    private

    attr_reader :tenant, :attributes, :patient_lookup, :provider_lookup, :task_creator

    def required_attribute(name)
      value = attributes[name]
      raise KeyError, "missing required field: #{name}" if value.blank?

      value
    end
  end
end
