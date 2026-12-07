require "test_helper"

class OrdersAuthorizationTest < ActionDispatch::IntegrationTest
  setup do
    @product = create_product
    @alice = create_user(name: "Alice")
    @bob = create_user(name: "Bob")
    @admin = create_user(name: "Admin", admin: true)
    @alice_order = create_order_for(@alice, @product)
    @bob_order = create_order_for(@bob, @product, quantity: 3)
  end

  test "order history requires login" do
    get orders_path
    assert_redirected_to login_path
  end

  test "users see only their own orders" do
    log_in_as(@alice)
    get orders_path
    assert_response :success
    assert_select ".order-row", 1
    assert_select "##{ActionView::RecordIdentifier.dom_id(@alice_order)}"

    get order_path(@alice_order)
    assert_response :success
  end

  test "users cannot view another user's order" do
    log_in_as(@alice)
    get order_path(@bob_order)
    assert_redirected_to orders_path
    follow_redirect!
    assert_select ".flash-alert", text: "You can only view your own orders."
  end

  test "users cannot edit or delete orders" do
    log_in_as(@alice)
    get edit_order_path(@alice_order)
    assert_redirected_to root_path

    assert_no_difference("Order.count") { delete order_path(@alice_order) }
  end

  test "admin sees every order and can update and delete them" do
    log_in_as(@admin)
    get orders_path
    assert_select ".order-row", 2

    get order_path(@bob_order)
    assert_response :success

    get orders_path(status: "Shipped")
    assert_select ".order-row", 0

    patch order_path(@bob_order), params: { order: { status: "Shipped" } }
    assert_redirected_to order_path(@bob_order)
    assert_equal "Shipped", @bob_order.reload.status

    patch order_path(@bob_order), params: { order: { status: "Lost" } }
    assert_response :unprocessable_entity

    assert_difference("Order.count", -1) { delete order_path(@bob_order) }
  end
end
