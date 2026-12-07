Rails.application.routes.draw do
  resource :session

  resources :clients do
    patch :locate, on: :member
  end
  resources :products do
    get :price_list, on: :collection
    resources :stock_movements, only: %i[index new create], path: "stock"
  end
  resources :orders do
    member do
      patch :deliver
      patch :cancel
      patch :reopen
    end
  end
  get "stock" => "stock#edit", as: :stock
  post "stock" => "stock#update"
  resources :payments, except: :show
  resources :users, except: :show
  get "mas" => "more#show", as: :more
  get "reportes" => "reports#show", as: :reports
  get "medallas" => "medals#show", as: :medals
  resource :settings, only: %i[edit update], path: "ajustes"

  get "up" => "rails/health#show", as: :rails_health_check
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  root "dashboard#show"
end
