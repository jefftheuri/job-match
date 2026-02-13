Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # ---- JSON API ----
  namespace :api do
    resources :companies, only: [:index, :show, :create, :update, :destroy]
    resources :roles, only: [:index, :show, :create, :update, :destroy]
    resources :jobs, only: [:index, :show]
    resources :matches, only: [:index, :show]

    post "webhooks/run", to: "webhooks#run"
  end

  # ---- Dashboard UI ----
  namespace :dashboard do
    root "overview#index"

    resources :companies
    resources :roles
    resources :jobs, only: [:index, :show]
    resources :matches, only: [:index, :show]
    resources :runs, only: [:index, :show] do
      collection do
        post :trigger
      end
    end
  end

  root "dashboard/overview#index"
end
