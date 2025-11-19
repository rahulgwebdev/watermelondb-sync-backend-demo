Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # WatermelonDB Sync API
  namespace :api do
    namespace :v1 do
      # Main sync endpoint (handles both push and pull)
      post "sync", to: "sync#sync"
      
      # Separate pull and push endpoints (matches forz.io pattern)
      post "sync/pull/:timestamp", to: "sync#pull"
      post "sync/push", to: "sync#push"
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
