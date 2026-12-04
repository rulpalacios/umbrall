module Admin
  class UsersController < ApplicationController
    def index
      authorize User
      @users = policy_scope(User).order(created_at: :desc)
    end
  end
end
