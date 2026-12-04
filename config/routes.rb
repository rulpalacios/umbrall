Rails.application.routes.draw do
  # Canonical host: umbrall.app -> https://www.umbrall.app (same path and query).
  constraints(host: "umbrall.app") do
    match "(*path)", via: :all, to: redirect(status: 301) { |_params, request|
      "https://www.umbrall.app#{request.fullpath}"
    }
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  root "home#show"
  resource :privacy, only: :show, path: "privacidad", controller: "privacy"
  resource :terms, only: :show, path: "terminos", controller: "terms"
  resource :contact, only: :show, path: "contacto", controller: "contact"

  resource :session, only: :new, path: "sesion", path_names: { new: "nueva" }
  match "auth/:provider/callback", to: "sessions#create", via: :get, constraints: { provider: /apple|google_oauth2/ }

  resource :now, only: :show, path: "ahora", controller: "now"
  resource :playback, only: :show, path: "escuchar", controller: "playback"

  namespace :admin do
    resources :users, only: :index, path: "usuarios"
  end
end
