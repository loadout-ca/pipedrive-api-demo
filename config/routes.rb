Rails.application.routes.draw do
  root "dashboard#index"
  
  get "configuration", to: "configuration#index", as: :configuration
  patch "configuration", to: "configuration#update"
  post "configuration", to: "configuration#update"
  
  resources :deals, only: [:index, :show, :new, :create]
  resources :people, only: [:index, :show, :new, :create]
  resources :organizations, only: [:index, :show]
  
  get "search", to: "search#index", as: :search
  get "search/deals", to: "search#deals", as: :search_deals
  get "search/people", to: "search#people", as: :search_people
  get "search/organizations", to: "search#organizations", as: :search_organizations
end
