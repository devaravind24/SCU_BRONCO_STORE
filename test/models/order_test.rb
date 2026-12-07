require "test_helper"

class OrderTest < ActiveSupport::TestCase
  test "validates required fields and pay type" do
    order = Order.new(pay_type: "Bitcoin")
    assert_not order.valid?
    %i[name address email user].each { |field| assert order.errors[field].any?, "#{field} should be invalid" }
    assert_includes order.errors[:pay_type], "is not included in the list"
  end

  test "moves line items from a cart to the order" do
    user = create_user
    product = create_product(price: 12)
    cart = Cart.create!
    cart.add_product(product).save!
    cart.add_product(product).save!

    order = user.orders.build(name: "A", email: "a@scu.edu", address: "Campus", pay_type: "Check")
    order.add_line_items_from_cart(cart)
    order.save!
    Cart.destroy(cart.id)

    assert_equal 1, order.line_items.count
    assert_equal 24, order.reload.total_price
    assert_nil order.line_items.first.cart_id
  end
end
