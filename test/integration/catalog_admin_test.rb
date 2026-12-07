require "test_helper"

class CatalogAdminTest < ActionDispatch::IntegrationTest
  setup do
    @apparel = create_category(name: "Apparel")
    @tech = create_category(name: "Tech")
    @hoodie = create_product(name: "Bronco Hoodie", price: 55, category: @apparel)
    @charger = create_product(name: "USB Charger", price: 30, category: @tech, description: "Fast USB-C charger")
    @user = create_user
    @admin = create_user(name: "Admin", admin: true)
  end

  test "anyone can browse and filter products" do
    get products_path
    assert_response :success
    assert_select ".product-card", 2

    get products_path(category_id: @tech.id)
    assert_select ".product-card", 1
    assert_select ".product-card-title", text: "USB Charger"

    get products_path(q: "hoodie")
    assert_select ".product-card", 1

    get products_path(min_price: 40)
    assert_select ".product-card", 1

    get products_path(q: "nothing here")
    assert_select ".empty-state"
  end

  test "anyone can browse categories" do
    get categories_path
    assert_response :success
    assert_select ".collection-card", 2

    get category_path(@apparel)
    assert_response :success
    assert_select ".product-card", 1
  end

  test "regular users cannot manage products or categories" do
    log_in_as(@user)

    get new_product_path
    assert_redirected_to root_path

    assert_no_difference("Product.count") do
      post products_path, params: { product: { name: "Sneaky", price: 1, description: "x", category_id: @apparel.id } }
    end

    assert_no_difference("Category.count") do
      post categories_path, params: { category: { name: "Sneaky" } }
    end

    assert_no_difference("Product.count") { delete product_path(@hoodie) }
  end

  test "admin has full CRUD on products" do
    log_in_as(@admin)

    get new_product_path
    assert_response :success

    assert_difference("Product.count") do
      post products_path, params: { product: { name: "Laptop Sleeve", price: 34.5, description: "Padded sleeve", category_id: @tech.id } }
    end
    product = Product.find_by!(name: "Laptop Sleeve")
    assert_redirected_to product_path(product)

    get edit_product_path(product)
    assert_response :success

    patch product_path(product), params: { product: { price: 29.99 } }
    assert_equal BigDecimal("29.99"), product.reload.price

    patch product_path(product), params: { product: { price: -5 } }
    assert_response :unprocessable_entity

    assert_difference("Product.count", -1) { delete product_path(product) }
  end

  test "admin has full CRUD on categories" do
    log_in_as(@admin)

    assert_difference("Category.count") do
      post categories_path, params: { category: { name: "Dorm", description: "Dorm gear" } }
    end
    category = Category.find_by!(name: "Dorm")

    patch category_path(category), params: { category: { name: "Dorm & Living" } }
    assert_equal "Dorm & Living", category.reload.name

    post categories_path, params: { category: { name: "" } }
    assert_response :unprocessable_entity

    assert_difference("Category.count", -1) { delete category_path(category) }
  end

  test "a category with products cannot be deleted" do
    log_in_as(@admin)
    assert_no_difference("Category.count") { delete category_path(@apparel) }
    follow_redirect!
    assert_select ".flash-alert"
  end
end
