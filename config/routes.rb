Rails.application.routes.draw do
  # Root route
  root 'home#index'

  # Resources
  resources :recipes, only: [:index, :show]
  resources :restaurants, only: [:index, :show]
  resources :cuisine_types, only: [:index, :show]

  # Search route
  get 'search', to: 'home#search'

  # Static pages
  get 'about', to: 'pages#about'
end