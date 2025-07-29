Rails.application.routes.draw do
  # Defines the root path route ("/")
  root "home#index"
  
  resources :floors do
    resources :rooms, only: [:new, :create]
  end
  resources :rooms, only: [:index, :new, :create, :edit, :update, :destroy, :show]
  resources :beds do
    resources :nursing_records, only: [:new, :create, :index]
    resources :nursing_appointments, only: [:new, :create, :index]
  end
  resources :patients
  resources :nursing_records
  resources :nursing_appointments do
    member do
      patch :complete
    end
  end
  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :rails_pwa_service_worker
end
