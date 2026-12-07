require "test_helper"

class LineItemTest < ActiveSupport::TestCase
  setup do
    @tee = create_product(name: "Sized Tee", price: 20)
    @tee.update!(sizes: "S, M, L")
    @mug = create_product(name: "Mug", price: 10)
    @cart = Cart.create!
  end

  test "a sized product needs a valid size" do
    assert_not @cart.line_items.build(product: @tee, price: 20).valid?
    assert_not @cart.line_items.build(product: @tee, price: 20, size: "XXXL").valid?
    assert @cart.line_items.build(product: @tee, price: 20, size: "M").valid?
  end

  test "a product without sizes cannot have a size" do
    assert @cart.line_items.build(product: @mug, price: 10).valid?
    assert_not @cart.line_items.build(product: @mug, price: 10, size: "M").valid?
  end

  test "quantity must be between 1 and 99" do
    assert_not @cart.line_items.build(product: @mug, price: 10, quantity: 0).valid?
    assert_not @cart.line_items.build(product: @mug, price: 10, quantity: 100).valid?
  end
end
