class FavoritesController < ApplicationController
  before_action :require_login

  def index
    @favorites = current_user.favorites.includes(product: [ :category, :reviews ]).order(created_at: :desc)
  end

  def create
    product = Product.find(params[:product_id])
    favorite = current_user.favorites.find_or_initialize_by(product: product)

    if favorite.persisted? || favorite.save
      redirect_back_or_to product, notice: "#{product.name} is in your wishlist."
    else
      redirect_back_or_to product, alert: favorite.errors.full_messages.to_sentence
    end
  end

  def destroy
    favorite = current_user.favorites.find_by(id: params[:id])

    if favorite
      favorite.destroy
      redirect_back_or_to favorites_path, notice: "#{favorite.product.name} was removed from your wishlist.", status: :see_other
    else
      redirect_to favorites_path, alert: "You can only change your own wishlist.", status: :see_other
    end
  end
end
