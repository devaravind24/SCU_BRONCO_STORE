class LineItemsController < ApplicationController
  before_action :set_cart
  before_action :set_line_item, only: %i[ update destroy ]

  def create
    product = Product.find(params[:product_id])
    quantity = params[:quantity].presence&.to_i || 1
    @line_item = @cart.add_product(product, size: params[:size], quantity: quantity)

    if quantity.positive? && @line_item.save
      label = [ product.name, @line_item.size ].compact.join(", size ")
      redirect_to cart_path, notice: "#{label} was added to your bag."
    else
      message = quantity.positive? ? @line_item.errors.full_messages.to_sentence : "Quantity must be at least 1"
      message = "Please choose a size." if product.sized? && params[:size].blank?
      redirect_to product_path(product), alert: message
    end
  end

  def update
    if @line_item.update(quantity: params.dig(:line_item, :quantity))
      redirect_to cart_path, notice: "Quantity updated."
    else
      redirect_to cart_path, alert: @line_item.errors.full_messages.to_sentence
    end
  end

  def destroy
    @line_item.destroy
    redirect_to cart_path, notice: "#{@line_item.product.name} was removed from your bag.", status: :see_other
  end

  private

  def set_line_item
    @line_item = @cart.line_items.find_by(id: params[:id])
    redirect_to cart_path, alert: "That item is not in your bag." unless @line_item
  end
end
