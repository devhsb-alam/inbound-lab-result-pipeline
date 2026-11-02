require_relative "../application"

Rails.application.configure do
  config.eager_load = false
  config.cache_classes = true
  config.consider_all_requests_local = true
  config.active_support.deprecation = :stderr
end
