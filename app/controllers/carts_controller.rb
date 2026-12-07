class CartsController < ApplicationController
  before_action :set_cart

  def show
    @line_items = @cart.line_items.includes(product: :category).order(:created_at)
  end

  def destroy
    @cart.line_items.destroy_all
    redirect_to cart_path, notice: "Your cart is now empty.", status: :see_other
  end
end
