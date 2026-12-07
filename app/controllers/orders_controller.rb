class OrdersController < ApplicationController
  before_action :require_login
  before_action :require_admin, only: %i[ edit update destroy ]
  before_action :set_order, only: %i[ show edit update destroy ]
  before_action :authorize_order, only: :show
  before_action :set_cart, only: %i[ new create ]
  before_action :ensure_cart_has_items, only: %i[ new create ]

  def index
    @orders = admin? ? Order.all : current_user.orders
    @orders = @orders.with_status(params[:status]) if Order::STATUSES.include?(params[:status])
    @orders = @orders.includes(:user, line_items: :product).recent_first
  end

  def show
  end

  def new
    @order = current_user.orders.build(name: current_user.name, email: current_user.email)
  end

  def edit
  end

  def create
    @order = current_user.orders.build(order_params)
    @order.add_line_items_from_cart(@cart)

    if @order.save
      Cart.destroy(@cart.id)
      session.delete(:cart_id)
      redirect_to @order, notice: "Thank you! Your order has been placed."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @order.update(admin_order_params)
      redirect_to @order, notice: "Order was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @order.destroy
    redirect_to orders_path, notice: "Order was successfully deleted.", status: :see_other
  end

  private

  def set_order
    @order = Order.includes(:user, line_items: :product).find(params[:id])
  end

  def authorize_order
    return if admin? || @order.user_id == current_user.id

    redirect_to orders_path, alert: "You can only view your own orders."
  end

  def ensure_cart_has_items
    return if @cart.line_items.exists?

    redirect_to products_path, alert: "Your cart is empty."
  end

  def order_params
    params.require(:order).permit(:name, :address, :email, :pay_type)
  end

  def admin_order_params
    params.require(:order).permit(:name, :address, :email, :pay_type, :status)
  end
end
