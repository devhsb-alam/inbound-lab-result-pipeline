module InboundLabResult
  class PatientLookup
    class NoMatch < StandardError; end
    class AmbiguousMatch < StandardError; end

    def self.call(tenant:, attributes:)
      scope = tenant.patients
      matches = if attributes[:external_id].present?
                  scope.where(external_id: attributes[:external_id])
                else
                  scope.where("LOWER(first_name) = ? AND LOWER(last_name) = ? AND date_of_birth = ?",
                    attributes.fetch(:first_name).downcase,
                    attributes.fetch(:last_name).downcase,
                    attributes.fetch(:date_of_birth))
                end
      raise NoMatch, "patient could not be matched" if matches.empty?
      raise AmbiguousMatch, "patient match was ambiguous" if matches.many?

      matches.first
    end
  end
end
