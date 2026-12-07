class CategoriesController < ApplicationController
  before_action :require_admin, except: %i[ index show ]
  before_action :set_category, only: %i[ show edit update destroy ]

  def index
    @categories = Category.ordered.includes(:products)
  end

  def show
    @products = @category.products.includes(:category, :reviews).featured_first
  end

  def new
    @category = Category.new
  end

  def edit
  end

  def create
    @category = Category.new(category_params)

    if @category.save
      redirect_to @category, notice: "Category was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @category.update(category_params)
      redirect_to @category, notice: "Category was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @category.destroy
      redirect_to categories_path, notice: "Category was successfully deleted.", status: :see_other
    else
      redirect_to @category, alert: @category.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  def set_category
    @category = Category.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name, :description, :position)
  end
end
