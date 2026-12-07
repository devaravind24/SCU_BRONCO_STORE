require "test_helper"

class ReviewTest < ActiveSupport::TestCase
  setup do
    @user = create_user
    @product = create_product
  end

  test "rating must be between 1 and 5" do
    [ 0, 6, nil ].each do |rating|
      review = Review.new(user: @user, product: @product, rating: rating, comment: "Nice")
      assert_not review.valid?, "rating #{rating.inspect} should be invalid"
    end
    assert Review.new(user: @user, product: @product, rating: 4, comment: "Nice").valid?
  end

  test "comment is required" do
    review = Review.new(user: @user, product: @product, rating: 4, comment: "")
    assert_not review.valid?
    assert_includes review.errors[:comment], "can't be blank"
  end

  test "one review per user per product" do
    Review.create!(user: @user, product: @product, rating: 4, comment: "First")
    second = Review.new(user: @user, product: @product, rating: 2, comment: "Second")
    assert_not second.valid?
    assert_includes second.errors[:user_id], "has already reviewed this product"
  end
end
