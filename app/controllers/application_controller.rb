class ApplicationController < ActionController::Base
  include CurrentCart

  helper_method :current_user, :logged_in?, :admin?, :nav_categories, :favorite_ids

  private

  def current_user
    return unless session[:user_id]

    @current_user ||= User.find_by(id: session[:user_id])
  end

  def logged_in?
    current_user.present?
  end

  def admin?
    logged_in? && current_user.admin?
  end

  def nav_categories
    @nav_categories ||= Category.ordered.to_a
  end

  def favorite_ids
    @favorite_ids ||= logged_in? ? current_user.favorites.pluck(:product_id, :id).to_h : {}
  end

  def start_session_for(user)
    cart_id = session[:cart_id]
    return_to = session[:return_to]
    reset_session
    session[:cart_id] = cart_id if cart_id
    session[:user_id] = user.id
    return_to
  end

  def require_login
    return if logged_in?

    session[:return_to] = request.fullpath if request.get?
    redirect_to login_path, alert: "Please log in to continue."
  end

  def require_admin
    return if admin?

    redirect_to root_path, alert: "Only administrators can do that."
  end
end
