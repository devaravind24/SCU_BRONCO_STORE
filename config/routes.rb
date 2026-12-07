Rails.application.routes.draw do
  root "store#index"

  get "signup", to: "users#new", as: :signup
  resources :users, only: %i[ new create ]
  get "account", to: "users#show", as: :account

  get "login", to: "sessions#new", as: :login
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  resources :categories

  resources :products do
    resources :reviews, only: %i[ create edit update destroy ]
  end

  resources :reviews, only: :index
  resources :favorites, only: %i[ index create destroy ]

  resource :cart, only: %i[ show destroy ]
  resources :line_items, only: %i[ create update destroy ]

  resources :orders

  get "up" => "rails/health#show", as: :rails_health_check
end
