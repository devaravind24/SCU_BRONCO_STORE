class Product < ApplicationRecord
  SORT_OPTIONS = {
    "featured" => "Featured",
    "newest" => "Newest",
    "name" => "Name (A to Z)",
    "price_low" => "Price: low to high",
    "price_high" => "Price: high to low"
  }.freeze

  IMAGE_DIRECTORY = Rails.root.join("app/assets/images/products")

  belongs_to :category
  has_many :line_items
  has_many :reviews, dependent: :destroy
  has_many :favorites, dependent: :destroy

  before_validation :normalize_sizes
  before_destroy :ensure_not_ordered, prepend: true

  validates :name, presence: true, uniqueness: { case_sensitive: false }, length: { maximum: 120 }
  validates :description, presence: true
  validates :price, numericality: { greater_than_or_equal_to: 0.01, less_than: 100_000 }
  validates :image, inclusion: { in: ->(_) { image_choices }, message: "must be one of the product photos" }, allow_blank: true
  validates :sizes, format: { with: /\A[A-Za-z0-9 ]+(,[A-Za-z0-9 ]+)*\z/, message: "must be a comma separated list such as S, M, L" }, allow_blank: true

  scope :search, ->(term) { where("products.name LIKE :q OR products.description LIKE :q", q: "%#{sanitize_sql_like(term)}%") }
  scope :in_category, ->(category_id) { where(category_id: category_id) }
  scope :min_price, ->(amount) { where(price: amount..) }
  scope :max_price, ->(amount) { where(price: ..amount) }
  scope :featured_first, -> { order(featured: :desc, created_at: :desc, id: :desc) }

  def self.image_choices
    Dir.glob(IMAGE_DIRECTORY.join("*.{jpg,jpeg,png,webp}")).map { |path| File.basename(path) }.sort
  end

  def self.filtered_by(params)
    products = includes(:category, :reviews)
    products = products.search(params[:q].to_s.strip) if params[:q].present?
    products = products.in_category(params[:category_id]) if params[:category_id].present?
    low = parse_price(params[:min_price])
    high = parse_price(params[:max_price])
    products = products.min_price(low) if low
    products = products.max_price(high) if high
    products.sorted_by(params[:sort])
  end

  def self.sorted_by(key)
    case key
    when "newest" then order(created_at: :desc, id: :desc)
    when "name" then order(:name)
    when "price_low" then order(:price, :name)
    when "price_high" then order(price: :desc, name: :asc)
    else featured_first
    end
  end

  def self.parse_price(value)
    return if value.blank?

    amount = BigDecimal(value.to_s.strip, exception: false)
    amount if amount && amount >= 0
  end

  def size_options
    sizes.to_s.split(",").map(&:strip).reject(&:blank?)
  end

  def sized?
    size_options.any?
  end

  def image_path_for_view
    "products/#{image}" if image.present? && self.class.image_choices.include?(image)
  end

  def rated_reviews
    reviews.select(&:persisted?)
  end

  def average_rating
    ratings = rated_reviews.map(&:rating)
    return if ratings.empty?

    (ratings.sum.to_f / ratings.size).round(1)
  end

  def related(limit = 4)
    category.products.where.not(id: id).includes(:category, :reviews).featured_first.limit(limit)
  end

  def clearance?
    category&.name == "Clearance"
  end

  private

  def normalize_sizes
    self.sizes = size_options.join(", ").presence
  end

  def ensure_not_ordered
    if line_items.where.not(order_id: nil).exists?
      errors.add(:base, "This product is part of a customer order and cannot be deleted")
      throw :abort
    end

    line_items.where(order_id: nil).delete_all
  end
end
