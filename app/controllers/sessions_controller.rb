class SessionsController < ApplicationController
  allow_unauthenticated_access

  def new
    redirect_to now_path if authenticated?
  end

  def create
    user = Users::FromOmniauth.call(request.env["omniauth.auth"])
    start_new_session_for user
    redirect_to after_authentication_url
  end
end
