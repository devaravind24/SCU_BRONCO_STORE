class Order < ApplicationRecord
  PAY_TYPES = [ "Credit card", "Check", "Purchase order" ].freeze
  STATUSES = [ "Pending", "Shipped", "Delivered", "Cancelled" ].freeze

  belongs_to :user
  has_many :line_items, dependent: :destroy

  validates :name, :address, :email, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :pay_type, inclusion: { in: PAY_TYPES }
  validates :status, inclusion: { in: STATUSES }

  scope :recent_first, -> { order(created_at: :desc, id: :desc) }
  scope :with_status, ->(status) { where(status: status) }

  def add_line_items_from_cart(cart)
    cart.line_items.each do |item|
      item.cart_id = nil
      line_items << item
    end
  end

  def total_price
    line_items.to_a.sum(&:total_price)
  end

  def total_items
    line_items.to_a.sum(&:quantity)
  end
end
