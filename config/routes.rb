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

  # Two-factor auth: the post-password challenge, admin TOTP setup, and the
  # account-settings toggles. Challenge/setup run in the pending (pre-session) state.
  resource :two_factor_challenge, only: %i[show create], path: "verificare-doi-pasi" do
    post :resend
  end
  resource :two_factor_setup, only: %i[show create], path: "configurare-doi-pasi"
  resource :two_factor_settings, only: %i[update] do
    post :recovery_codes
  end

  # Email verification
  resource :email_verification, only: %i[show update] do
    get  :verify_by_token, on: :collection
    post :resend,          on: :collection
  end

  # Password reset
  # Member routes keyed by :token (not :id) — the mailer and controllers address
  # resets via the reset token, e.g. edit_password_reset_url(token: ...).
  resources :password_resets, param: :token, only: %i[new create edit update] do
    collection do
      get  :check
      post :verify_code
      get  :verify_by_token
    end
  end

  # Payments
  resources :checkouts, only: %i[new create] do
    get :success, on: :collection
  end
  post "webhooks/stripe", to: "stripe_webhooks#create"
  # Profitshare affiliate conversion postback (token-gated; GET or POST).
  match "webhooks/profitshare", to: "webhooks/profitshare#create", via: %i[get post]

  # Dev testing helpers (never reached in production — controller guards with Rails.env check)
  if Rails.env.development?
    scope "/_test" do
      post "credits",       to: "testing#set_credits",      as: :test_set_credits
      post "free_used",     to: "testing#set_free_used",    as: :test_set_free_used
      post "login",         to: "testing#login_as_test_user", as: :test_login
      post "logout",        to: "testing#logout",           as: :test_logout
      post "reset_free",    to: "testing#reset_free",       as: :test_reset_free
    end
  end

  root "guides#index"
  get  "ghiduri",  to: "guides#catalog", as: :catalog
  get  "sitemap.xml", to: "sitemaps#index", as: :sitemap, defaults: { format: "xml" }
  post "identify", to: "part_identifications#create"
  post "search",   to: "searches#create"

  resource :ai_consent, only: %i[create destroy]
  resource :notification_settings, only: %i[update]

  # Legal & help pages
  get "confidentialitate", to: "pages#privacy",  as: :privacy
  get "termeni",           to: "pages#terms",    as: :terms
  get "cum-functioneaza",  to: "pages#how_to",   as: :how_to
  get "credite",           to: "pages#pricing",  as: :pricing

  get "ghidurile-mele", to: "favorites#index", as: :favorites

  # Cartea tehnică a casei (home inventory + maintenance reminders)
  resources :home_items, path: "casa-mea"
  resources :maintenance_reminders, only: %i[update destroy]

  # Guide requests ("Cere un ghid")
  resources :guide_requests, path: "cereri-ghiduri", only: %i[index create]

  # Public specialist directory & profiles
  resources :specialists, only: %i[index show], param: :slug, path: "specialisti" do
    member { post :contact }
    resource :job_request, only: %i[new create], path: "trimite"  # client sends a fișă
  end

  # A specialist's inbox of received job requests (fișe).
  get   "lucrari-primite",     to: "specialist_leads#index",  as: :specialist_leads
  patch "lucrari-primite/:id", to: "specialist_leads#update", as: :specialist_lead

  # A client's own sent requests, with the specialist's current status.
  get "cererile-mele", to: "client_requests#index", as: :client_requests

  # Public explainer + self-service application to become a specialist.
  get "devino-specialist", to: "pages#specialist_info", as: :specialist_info
  resource :specialist_application, only: %i[show new create edit update],
           path: "contul-meu/specialist"

  # A specialist marks a guide as reviewed (admin confirms later)
  resources :guide_approvals, only: %i[create destroy]

  # Private AI history ("Întrebările mele"). The /tot route must precede /:id.
  get    "intrebarile-mele",     to: "ai_interactions#index",       as: :ai_interactions
  delete "intrebarile-mele/tot", to: "ai_interactions#destroy_all", as: :destroy_all_ai_interactions
  patch  "intrebarile-mele/:id", to: "ai_interactions#update",       as: :ai_interaction
  delete "intrebarile-mele/:id", to: "ai_interactions#destroy"

  # Public shared Q&A ("Ce au mai întrebat alții")
  get  "intrebari",         to: "shared_questions#index", as: :shared_questions
  get  "intrebari/:id",     to: "shared_questions#show",  as: :shared_question
  post "intrebari/:id/vot", to: "shared_questions#vote",  as: :vote_shared_question

  # Admin panel (custom; gated by require_admin). The public URL is behind an
  # obscure, ENV-configurable path to deter brute-force bots scanning /admin.
  # Route helpers (admin_*_path) and the Admin:: controllers are unchanged.
  namespace :admin, path: ENV.fetch("ADMIN_PATH", "panou-9x2k") do
    root "dashboard#index"
    resources :users, only: %i[index edit update destroy] do
      patch :reset_two_factor, on: :member
    end
    resources :guides, only: %i[index edit update destroy], param: :slug do
      post :announce, on: :member
    end
    resources :ai_interactions, only: %i[index destroy] do
      patch :toggle_hidden, on: :member
    end
    resources :reviews, only: %i[index destroy]
    resources :tools, only: %i[index edit update]
    resources :specialists do
      member do
        patch :approve
        patch :reject
        patch :suspend
        patch :toggle_featured
      end
    end
    resources :guide_approvals, only: %i[index update destroy]
    resources :guide_requests, only: %i[index] do
      member do
        post :generate
        patch :reject
      end
    end
    resource :settings, only: %i[show update]
    resources :job_requests, only: %i[index]
    resource :broadcast, only: %i[show] do
      post :preview
      post :deliver
    end
  end

  resources :guides, only: %i[index show], param: :slug do
    resource :review, only: %i[create destroy]
    resource :favorite, only: %i[create destroy]
    resources :repair_sessions, only: %i[new create], shallow: true
  end

  resources :repair_sessions, only: %i[show update destroy] do
    member do
      patch :advance_step
      patch :retreat_step
      patch :confirm_gate
      post :ask_ai
      post :upload_photo
      post :save
    end
  end
end
