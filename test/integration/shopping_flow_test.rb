require "test_helper"

class ShoppingFlowTest < ActionDispatch::IntegrationTest
  setup do
    @product = create_product(name: "Bronco Hoodie", price: 50)
    @user = create_user(name: "Alex Rivera")
  end

  test "home page and navigation render" do
    get root_path
    assert_response :success
    assert_select ".category-nav a", text: "Shop all"
    assert_select ".header-search input[name=?]", "q"
    assert_select ".product-card", 1
  end

  test "product detail page has the add to cart button" do
    get product_path(@product)
    assert_response :success
    assert_select "form[action=?] #add-to-cart", line_items_path
    assert_select "#add-to-cart", text: /Add to Cart/
  end

  test "adding to cart, updating and removing items" do
    post line_items_path(product_id: @product.id)
    assert_redirected_to cart_path
    post line_items_path(product_id: @product.id)

    get cart_path
    assert_response :success
    assert_select ".line-row", 1
    assert_select ".cart-count", text: "2"

    item = LineItem.last
    patch line_item_path(item), params: { line_item: { quantity: 5 } }
    assert_equal 5, item.reload.quantity

    patch line_item_path(item), params: { line_item: { quantity: 0 } }
    assert_equal 5, item.reload.quantity

    delete line_item_path(item)
    assert_not LineItem.exists?(item.id)
  end

  test "a visitor cannot touch another cart's line items" do
    other_cart = Cart.create!
    other_item = other_cart.add_product(@product)
    other_item.save!

    post line_items_path(product_id: @product.id)
    delete line_item_path(other_item)

    assert LineItem.exists?(other_item.id)
  end

  test "checkout requires login and the order belongs to the user" do
    post line_items_path(product_id: @product.id)
    post line_items_path(product_id: @product.id)

    get new_order_path
    assert_redirected_to login_path

    log_in_as(@user)
    assert_redirected_to new_order_path
    follow_redirect!
    assert_response :success

    assert_difference("Order.count") do
      post orders_path, params: { order: { name: "Alex Rivera", email: "alex@scu.edu", address: "500 El Camino Real", pay_type: "Credit card" } }
    end

    order = Order.last
    assert_redirected_to order_path(order)
    assert_equal @user, order.user
    assert_equal 1, order.line_items.count
    assert_equal 2, order.line_items.first.quantity
    assert_equal 100, order.total_price

    get cart_path
    assert_select ".empty-state"
  end

  test "invalid checkout keeps the cart and shows errors" do
    log_in_as(@user)
    post line_items_path(product_id: @product.id)

    assert_no_difference("Order.count") do
      post orders_path, params: { order: { name: "", email: "bad", address: "", pay_type: "Cash" } }
    end

    assert_response :unprocessable_entity
    assert_select ".error-summary li", minimum: 3
    assert_equal 1, LineItem.where.not(cart_id: nil).count
  end

  test "checkout with an empty cart is blocked" do
    log_in_as(@user)
    get new_order_path
    assert_redirected_to products_path
  end

  test "sized products need a size and keep each size on its own line" do
    hoodie = create_product(name: "Sized Hoodie", price: 40)
    hoodie.update!(sizes: "S, M, L")

    get product_path(hoodie)
    assert_select ".size-option input[type=radio]", 3

    assert_no_difference("LineItem.count") { post line_items_path(product_id: hoodie.id) }
    assert_redirected_to product_path(hoodie)
    follow_redirect!
    assert_select ".flash-alert", text: "Please choose a size."

    post line_items_path(product_id: hoodie.id, size: "M", quantity: 2)
    post line_items_path(product_id: hoodie.id, size: "L")
    post line_items_path(product_id: hoodie.id, size: "M")

    assert_equal({ "M" => 3, "L" => 1 }, LineItem.where(product: hoodie).pluck(:size, :quantity).to_h)

    assert_no_difference("LineItem.count") { post line_items_path(product_id: hoodie.id, size: "XXXL") }

    get cart_path
    assert_select ".line-row", 2
    assert_match "Size M", response.body
  end
end
