Rails.application.routes.draw do
  # PWA
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Health check (Kamal)
  get "up" => "rails/health#show", as: :rails_health_check

  # Auth
  resource :session, only: %i[new create destroy]
  resource :registration, only: %i[new create]
  resource :password, only: %i[edit update]

  # Payments
  resources :checkouts, only: %i[new create] do
    get :success, on: :collection
  end
  post "webhooks/stripe", to: "stripe_webhooks#create"

  root "guides#index"
  post "identify", to: "part_identifications#create"

  resources :guides, only: %i[index show], param: :slug do
    resources :repair_sessions, only: %i[new create], shallow: true
  end

  resources :repair_sessions, only: %i[show update destroy] do
    member do
      patch :advance_step
      patch :retreat_step
      patch :confirm_gate
      post :ask_ai
      post :upload_photo
    end
  end
end
