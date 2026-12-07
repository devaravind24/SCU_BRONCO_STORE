class ProductsController < ApplicationController
  before_action :require_admin, except: %i[ index show ]
  before_action :set_product, only: %i[ show edit update destroy ]

  def index
    @categories = Category.ordered
    @products = Product.filtered_by(params)
    @category = @categories.find { |category| category.id.to_s == params[:category_id].to_s }
    @filtering = params.values_at(:q, :category_id, :min_price, :max_price).any?(&:present?)
  end

  def show
    load_reviews
    @related = @product.related
    @review = Review.new(rating: 5) if logged_in? && current_user.review_for(@product).nil?
  end

  def new
    @product = Product.new(category_id: params[:category_id])
  end

  def edit
  end

  def create
    @product = Product.new(product_params)

    if @product.save
      redirect_to @product, notice: "Product was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @product.update(product_params)
      redirect_to @product, notice: "Product was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @product.destroy
      redirect_to products_path, notice: "Product was successfully deleted.", status: :see_other
    else
      redirect_to @product, alert: @product.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def load_reviews
    @reviews = @product.reviews.includes(:user).recent_first
  end

  def product_params
    params.require(:product).permit(:name, :description, :image, :price, :sizes, :featured, :category_id)
  end
end
