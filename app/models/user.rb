class User < ApplicationRecord
  has_secure_password

  has_many :orders, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :favorite_products, through: :favorites, source: :product

  before_validation :normalize_email

  validates :name, presence: true, length: { maximum: 60 }
  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, allow_nil: true

  def favorited?(product)
    favorites.exists?(product_id: product.id)
  end

  def review_for(product)
    reviews.find_by(product_id: product.id)
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
