require "test_helper"

class ReviewsTest < ActionDispatch::IntegrationTest
  setup do
    @product = create_product
    @alice = create_user(name: "Alice")
    @bob = create_user(name: "Bob")
    @admin = create_user(name: "Admin", admin: true)
    @bob_review = @product.reviews.create!(user: @bob, rating: 2, comment: "Not for me")
  end

  test "product page shows reviews and the average rating" do
    @product.reviews.create!(user: @alice, rating: 4, comment: "Pretty good")
    get product_path(@product)
    assert_response :success
    assert_select ".review", 2
    assert_match "3.0 · 2 reviews", response.body
  end

  test "visitors must log in to review" do
    get product_path(@product)
    assert_select "form.review-form", 0

    assert_no_difference("Review.count") do
      post product_reviews_path(@product), params: { review: { rating: 5, comment: "Great" } }
    end
    assert_redirected_to login_path
  end

  test "logged in user can write, edit and delete their review" do
    log_in_as(@alice)
    get product_path(@product)
    assert_select "form.review-form"

    assert_difference("Review.count") do
      post product_reviews_path(@product), params: { review: { rating: 5, comment: "Love it" } }
    end
    review = Review.last
    assert_equal @alice, review.user
    assert_redirected_to product_path(@product, anchor: "reviews")

    get edit_product_review_path(@product, review)
    assert_response :success

    patch product_review_path(@product, review), params: { review: { rating: 4, comment: "Still good" } }
    assert_equal 4, review.reload.rating

    get reviews_path
    assert_select ".review", 1

    assert_difference("Review.count", -1) { delete product_review_path(@product, review) }
  end

  test "invalid review shows errors" do
    log_in_as(@alice)
    assert_no_difference("Review.count") do
      post product_reviews_path(@product), params: { review: { rating: 9, comment: "" } }
    end
    assert_response :unprocessable_entity
    assert_select ".error-summary li", minimum: 2
  end

  test "users cannot edit or delete someone else's review" do
    log_in_as(@alice)

    get edit_product_review_path(@product, @bob_review)
    assert_redirected_to product_path(@product)

    patch product_review_path(@product, @bob_review), params: { review: { rating: 5, comment: "Hacked" } }
    assert_equal "Not for me", @bob_review.reload.comment

    assert_no_difference("Review.count") { delete product_review_path(@product, @bob_review) }
  end

  test "admin can delete any review but not edit it" do
    log_in_as(@admin)
    get edit_product_review_path(@product, @bob_review)
    assert_redirected_to product_path(@product)

    assert_difference("Review.count", -1) { delete product_review_path(@product, @bob_review) }
  end
end
