require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "requires name and email" do
    user = User.new(password: "secret123")
    assert_not user.valid?
    assert_includes user.errors[:name], "can't be blank"
    assert_includes user.errors[:email], "can't be blank"
  end

  test "email is unique regardless of case" do
    create_user(email: "maya@scu.edu")
    duplicate = User.new(name: "Maya", email: "MAYA@scu.edu", password: "secret123")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:email], "has already been taken"
  end

  test "password must be at least six characters" do
    user = User.new(name: "Short", email: "short@scu.edu", password: "abc", password_confirmation: "abc")
    assert_not user.valid?
    assert user.errors[:password].any?
  end

  test "stores a password digest and authenticates" do
    user = create_user
    assert_not_equal ActiveSupport::TestCase::PASSWORD, user.password_digest
    assert user.authenticate(ActiveSupport::TestCase::PASSWORD)
    assert_not user.authenticate("wrong")
  end

  test "favorite products come through favorites" do
    user = create_user
    product = create_product
    user.favorites.create!(product: product)
    assert_equal [ product ], user.favorite_products.to_a
    assert user.favorited?(product)
  end
end
