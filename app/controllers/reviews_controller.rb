class ReviewsController < ApplicationController
  before_action :require_login
  before_action :set_product, except: :index
  before_action :set_review, only: %i[ edit update destroy ]
  before_action :authorize_owner, only: %i[ edit update ]
  before_action :authorize_owner_or_admin, only: :destroy

  def index
    @reviews = current_user.reviews.includes(:product).recent_first
  end

  def create
    @review = @product.reviews.build(review_params)
    @review.user = current_user

    if @review.save
      redirect_to product_path(@product, anchor: "reviews"), notice: "Thanks! Your review was posted."
    else
      @reviews = @product.reviews.where.not(id: nil).includes(:user).recent_first
      @related = @product.related
      render "products/show", status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @review.update(review_params)
      redirect_to product_path(@product, anchor: "reviews"), notice: "Your review was updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @review.destroy
    redirect_back_or_to product_path(@product, anchor: "reviews"), notice: "Review was deleted.", status: :see_other
  end

  private

  def set_product
    @product = Product.find(params[:product_id])
  end

  def set_review
    @review = @product.reviews.find(params[:id])
  end

  def authorize_owner
    return if @review.user_id == current_user.id

    redirect_to product_path(@product), alert: "You can only edit your own reviews."
  end

  def authorize_owner_or_admin
    return if @review.user_id == current_user.id || admin?

    redirect_to product_path(@product), alert: "You can only delete your own reviews."
  end

  def review_params
    params.require(:review).permit(:rating, :comment)
  end
end
