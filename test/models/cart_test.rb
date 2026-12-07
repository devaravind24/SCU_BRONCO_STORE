require "test_helper"

class CartTest < ActiveSupport::TestCase
  test "adding the same product twice increases quantity" do
    cart = Cart.create!
    product = create_product(price: 10)
    cart.add_product(product).save!
    cart.add_product(product).save!

    assert_equal 1, cart.line_items.count
    assert_equal 2, cart.total_items
    assert_equal 20, cart.total_price
  end

  test "line item keeps the price at the time it was added" do
    cart = Cart.create!
    product = create_product(price: 10)
    item = cart.add_product(product)
    item.save!
    product.update!(price: 99)

    assert_equal 10, item.reload.price
  end
end
