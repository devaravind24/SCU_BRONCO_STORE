require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "ordered by position then name" do
    later = Category.create!(name: "Clearance", position: 6)
    first = Category.create!(name: "Apparel", position: 1)
    middle = Category.create!(name: "Gifts", position: 4)
    assert_equal [ first, middle, later ], Category.ordered.to_a
  end

  test "name is required and unique" do
    Category.create!(name: "Gifts")
    duplicate = Category.new(name: "gifts")
    assert_not duplicate.valid?
    assert_not Category.new(name: "").valid?
  end
end
