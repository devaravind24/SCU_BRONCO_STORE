class StoreController < ApplicationController
  TILE_TITLES = {
    "Apparel" => "Crewnecks, tees and jackets",
    "Gifts" => "Something for every Bronco",
    "Gameday" => "Gear up for tip-off"
  }.freeze

  TILE_COVERS = {
    "Apparel" => "heritage-classic-crewneck.jpg",
    "Gifts" => "shortie-horse-plush.jpg",
    "Gameday" => "nike-rubber-basketball.jpg"
  }.freeze

  def index
    products = Product.includes(:category, :reviews).to_a
    @categories = Category.ordered.includes(:products)
    @featured = products.select(&:featured?).sort_by { |product| [ -product.created_at.to_i, -product.id ] }.first(8)
    @new_arrivals = products.sort_by { |product| [ -product.created_at.to_i, -product.id ] }.first(4)
    @top_rated = products.select(&:average_rating).sort_by { |product| [ -product.average_rating, -product.rated_reviews.size, product.name ] }.first(4)
    @hero_products = products.select { |product| product.featured? && product.image_path_for_view }.first(3)
    @tiles = build_tiles
    @promo_category = @categories.find { |category| category.name == "Supplies & Technology" }
    @promo_products = @promo_category ? @promo_category.products.select(&:image_path_for_view).sort_by { |product| [ product.featured? ? 0 : 1, product.name ] }.first(3) : []
    @product_count = products.size
  end

  private

  def build_tiles
    chosen = TILE_TITLES.keys.filter_map { |name| @categories.find { |category| category.name == name } }
    chosen = @categories.first(3) if chosen.empty?

    chosen.map do |category|
      photos = category.products.select(&:image_path_for_view)
      cover = photos.find { |product| product.image == TILE_COVERS[category.name] } || photos.max_by { |product| product.featured? ? 1 : 0 }
      [ category, cover, TILE_TITLES.fetch(category.name, category.description.presence || category.name) ]
    end
  end
end
