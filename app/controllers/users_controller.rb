class UsersController < ApplicationController
  before_action :require_login, only: :show

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if @user.save
      return_to = start_session_for(@user)
      redirect_to return_to.presence || root_path, notice: "Welcome to the Bronco Store, #{@user.name}!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @user = current_user
    @recent_orders = @user.orders.includes(line_items: :product).recent_first.limit(3)
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end
end
