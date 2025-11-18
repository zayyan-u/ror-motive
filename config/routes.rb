Rails.application.routes.draw do
  resources :drivers
  resources :vehicles
  resources :locations, only: [:create, :index] do
    collection do
      get :report
    end
  end

  # Health check endpoint
  get "up" => "rails/health#show", as: :rails_health_check
end
