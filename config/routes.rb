Rails.application.routes.draw do
  namespace :api do
    get '/card', to: 'cards#show'
    put '/card', to: 'cards#update'
    get '/admin/stock', to: 'admin#stock'
    get '/admin/finances', to: 'admin#finances'
  end
end
