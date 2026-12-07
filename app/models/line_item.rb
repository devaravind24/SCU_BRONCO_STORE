class LineItem < ApplicationRecord
  belongs_to :product
  belongs_to :cart, optional: true
  belongs_to :order, optional: true

  validates :quantity, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 99 }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validate :size_matches_product

  def total_price
    price * quantity
  end

  private

  def size_matches_product
    return unless product

    if product.sized?
      errors.add(:size, "must be selected") if size.blank?
      errors.add(:size, "is not available for this product") if size.present? && !product.size_options.include?(size)
    elsif size.present?
      errors.add(:size, "is not available for this product")
    end
  end
end
