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
  get 'pricing', to: 'marketing#pricing'
  get 'login', to: 'authentication#login'
  get 'forgot-password', to: 'authentication#forgot_password', as: :forgot_password
  get 'register', to: 'authentication#register'

  # Synthetic workspaces only. Never expose these previews as authenticated routes.
  if Rails.env.local?
    %w[app portal admin].each do |area|
      get "#{area}/dashboard", to: 'dashboards#show', as: "#{area}_dashboard", defaults: { area: area }
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get 'up' => 'rails/health#show', as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
