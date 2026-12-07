class Cart < ApplicationRecord
  has_many :line_items, dependent: :destroy

  def add_product(product, size: nil, quantity: 1)
    size = size.presence
    item = line_items.find_by(product_id: product.id, size: size)

    if item
      item.quantity += quantity
    else
      item = line_items.build(product: product, size: size, quantity: quantity, price: product.price)
    end

    item
  end

  def total_items
    line_items.sum(:quantity)
  end

  def total_price
    line_items.to_a.sum(&:total_price)
  end
end
