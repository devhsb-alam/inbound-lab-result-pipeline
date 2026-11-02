class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from InboundLabResult::PatientLookup::NoMatch, InboundLabResult::ProviderLookup::NoMatch,
              with: :render_not_found
  rescue_from InboundLabResult::PatientLookup::AmbiguousMatch, KeyError, with: :render_bad_request
  rescue_from JSON::ParserError, ActionController::ParameterMissing, with: :render_bad_request

  private

  def render_unprocessable_entity(error)
    Rails.logger.error("Inbound lab result validation failed: #{error.message}")
    render json: { data: nil, error: { code: "validation_error", message: error.message } },
           status: :unprocessable_entity
  end

  def render_not_found(error)
    Rails.logger.warn("Inbound lab result matching failed: #{error.message}")
    render json: { data: nil, error: { code: "match_not_found", message: error.message } },
           status: :not_found
  end

  def render_bad_request(error)
    Rails.logger.warn("Inbound lab result request rejected: #{error.message}")
    render json: { data: nil, error: { code: "invalid_request", message: error.message } },
           status: :bad_request
  end
end
