Rails.application.routes.draw do
  if Rails.env.in?(%w[development production staging])
    constraints ->(request) { Rails.env.development? || request.ssl? } do
      mount MissionControl::Jobs::Engine, at: '/jobs'
    end
  end

  if Rails.env.development?
    mount Lookbook::Engine, at: '/lookbook'
    mount LetterOpenerWeb::Engine, at: '/letter_opener'
  end

  root 'marketing#home'
  post 'waitlist', to: 'marketing/waitlist_entries#create', as: :waitlist
  get 'early-access', to: 'early_access#show', as: :early_access, defaults: { area: 'app' }
  post 'early-access', to: 'early_access#create'
  namespace :admin do
    resources :waitlist_entries, path: 'waitlist', only: %i[index show update] do
      get :export, on: :collection
    end
  end
  get 'pricing', to: 'marketing#pricing'
  get 'login', to: 'authentication#login'
  get 'forgot-password', to: 'authentication#forgot_password', as: :forgot_password
  get 'register', to: 'authentication#register'

  post 'register', to: 'authentication#create'
  post 'login', to: 'authentication#sign_in'
  get 'passwords/sent', to: 'authentication#recovery_sent', as: :recovery_sent
  post 'passwords/resend', to: 'authentication#resend', as: :resend_recovery
  post 'passwords', to: 'authentication#request_link'
  get 'account/confirm', to: 'authentication#confirm', as: :confirm_account
  post 'passwords/confirm', to: 'authentication#consume', as: :consume_account
  resource :account, only: :show do
    delete 'sessions/:id', action: :revoke, as: :session
    delete 'sessions', action: :revoke_all
    post 'email', action: :change_email
    post 'password', action: :change_password
  end
  delete 'logout', to: 'accounts#logout'

  get 'select-portal', to: 'spaces#portals', as: :select_portal
  get 'select-company', to: 'spaces#companies', as: :select_company
  get 'select-branch', to: 'spaces#branches', as: :select_branch
  resources :roles, only: %i[index create update]
  patch 'space', to: 'spaces#update', as: :space
  delete 'space/preference', to: 'spaces#forget', as: :space_preference

  %w[app portal admin].each do |area|
    get "#{area}/dashboard", to: 'dashboards#show', as: "#{area}_dashboard", defaults: { area: area }
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get 'up' => 'rails/health#show', as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
