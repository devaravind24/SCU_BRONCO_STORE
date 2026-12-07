module CurrentCart
  extend ActiveSupport::Concern

  included do
    helper_method :current_cart
  end

  private

  def current_cart
    @current_cart ||= Cart.find_by(id: session[:cart_id])
  end

  def set_cart
    @cart = current_cart || Cart.create!
    session[:cart_id] = @cart.id
    @current_cart = @cart
  end
end
