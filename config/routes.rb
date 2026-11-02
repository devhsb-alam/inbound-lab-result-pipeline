Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :lab_results, only: :create
    end
  end
end
