Rails.application.routes.draw do
  root 'dashboard#index'

  resources :strategies, only: [:show], param: :slug do
    post :backtest, on: :member
  end
end
