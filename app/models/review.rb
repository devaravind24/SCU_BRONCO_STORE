class Review < ApplicationRecord
  belongs_to :user
  belongs_to :product

  validates :rating, inclusion: { in: 1..5, message: "must be between 1 and 5" }
  validates :comment, presence: true, length: { minimum: 3, maximum: 1000 }
  validates :user_id, uniqueness: { scope: :product_id, message: "has already reviewed this product" }

  scope :recent_first, -> { order(created_at: :desc, id: :desc) }
end
