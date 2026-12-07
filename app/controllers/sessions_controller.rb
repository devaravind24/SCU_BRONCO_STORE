class SessionsController < ApplicationController
  def new
    redirect_to root_path, notice: "You are already logged in." if logged_in?
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)

    if user&.authenticate(params[:password])
      return_to = start_session_for(user)
      redirect_to return_to.presence || root_path, notice: "Welcome back, #{user.name}!"
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "You have been logged out.", status: :see_other
  end
end
