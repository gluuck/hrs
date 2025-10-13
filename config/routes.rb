# Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

Rails.application.routes.draw do
  # Defines the root path route ("/")
  root 'employees#index'
  
  # Route for model diagram
  get 'model_diagram', to: 'model_diagrams#show'
end
