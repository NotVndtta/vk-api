Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :students, only: [:create, :destroy], param: :user_id

      resources :schools, only: [] do
        resources :classes, only: [:index], controller: "school_classes" do
          resources :students, only: [:index]
        end
      end
    end
  end
end
