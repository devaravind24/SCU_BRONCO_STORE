require "test_helper"

class FavoritesTest < ActionDispatch::IntegrationTest
  setup do
    @product = create_product
    @alice = create_user(name: "Alice")
    @bob = create_user(name: "Bob")
  end

  test "wishlist requires login" do
    get favorites_path
    assert_redirected_to login_path

    assert_no_difference("Favorite.count") { post favorites_path(product_id: @product.id) }
  end

  test "user can add, view and remove a favorite" do
    log_in_as(@alice)

    assert_difference("Favorite.count") { post favorites_path(product_id: @product.id) }
    assert_no_difference("Favorite.count") { post favorites_path(product_id: @product.id) }

    get favorites_path
    assert_response :success
    assert_select ".wish-item", 1

    get product_path(@product)
    assert_select "button", text: /Remove from wishlist/

    favorite = @alice.favorites.first
    assert_difference("Favorite.count", -1) { delete favorite_path(favorite) }
  end

  test "user cannot change another user's wishlist" do
    bob_favorite = @bob.favorites.create!(product: @product)
    log_in_as(@alice)

    assert_no_difference("Favorite.count") { delete favorite_path(bob_favorite) }
    assert_redirected_to favorites_path

    get favorites_path
    assert_select ".wish-item", 0
  end
end
