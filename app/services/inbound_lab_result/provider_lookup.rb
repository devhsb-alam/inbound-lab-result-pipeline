module InboundLabResult
  class ProviderLookup
    class NoMatch < StandardError; end

    def self.call(tenant:, attributes:)
      scope = tenant.providers
      matches = if attributes[:npi].present?
                  scope.where(npi: attributes[:npi])
                else
                  scope.where("LOWER(first_name) = ? AND LOWER(last_name) = ?",
                    attributes.fetch(:first_name).downcase,
                    attributes.fetch(:last_name).downcase)
                end
      raise NoMatch, "provider could not be matched" if matches.empty?

      matches.first
    end
  end
end
