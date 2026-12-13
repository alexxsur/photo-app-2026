Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }
  get "payments/success", to: "payments#success", as: :payment_success
  get "payments/cancel", to: "payments#cancel", as: :payment_cancel
  post "payments/retry", to: "payments#retry_checkout", as: :retry_checkout_payments
  post "stripe/webhooks", to: "stripe_webhooks#create", as: :stripe_webhooks
  root "welcome#index"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
