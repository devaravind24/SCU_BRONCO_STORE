require "test_helper"

class ProductTest < ActiveSupport::TestCase
  setup do
    @apparel = create_category(name: "Apparel")
    @tech = create_category(name: "Tech")
    @hoodie = create_product(name: "Bronco Hoodie", price: 55, category: @apparel, description: "Red fleece hoodie")
    @cap = create_product(name: "Gold Cap", price: 20, category: @apparel, description: "Baseball cap")
    @charger = create_product(name: "USB Charger", price: 30, category: @tech, description: "Fast charger")
  end

  test "validates presence, uniqueness and price" do
    product = Product.new(name: "bronco hoodie", price: 0, description: "", category: @apparel)
    assert_not product.valid?
    assert_includes product.errors[:name], "has already been taken"
    assert_includes product.errors[:description], "can't be blank"
    assert product.errors[:price].any?
  end

  test "requires a category" do
    product = Product.new(name: "Loose Item", price: 5, description: "No category")
    assert_not product.valid?
    assert product.errors[:category].any?
  end

  test "image must be one of the local product photos" do
    @hoodie.image = "missing-photo.jpg"
    assert_not @hoodie.valid?
    assert @hoodie.errors[:image].any?

    @hoodie.image = ""
    assert @hoodie.valid?

    if (photo = Product.image_choices.first)
      @hoodie.image = photo
      assert @hoodie.valid?
      assert_equal "products/#{photo}", @hoodie.image_path_for_view
    end
  end

  test "sizes are cleaned up and listed" do
    @hoodie.update!(sizes: " s , M,L ,, XL ")
    assert_equal "s, M, L, XL", @hoodie.sizes
    assert_equal %w[s M L XL], @hoodie.size_options
    assert @hoodie.sized?
    assert_not @cap.sized?
  end

  test "featured products come first by default" do
    @charger.update!(featured: true)
    assert_equal @charger, Product.filtered_by({}).first
  end

  test "related products come from the same category" do
    assert_equal [ @cap ], @hoodie.related.to_a
  end

  test "filters by search term" do
    assert_equal [ @hoodie ], Product.filtered_by(q: "hoodie").to_a
    assert_equal [ @charger ], Product.filtered_by(q: "fast").to_a
  end

  test "filters by category and price range" do
    assert_equal [ @cap, @hoodie ].sort_by(&:id), Product.filtered_by(category_id: @apparel.id).to_a.sort_by(&:id)
    assert_equal [ @cap, @charger ], Product.filtered_by(min_price: "15", max_price: "35", sort: "price_low").to_a
    assert_equal [ @hoodie, @charger, @cap ], Product.filtered_by(sort: "price_high").to_a
  end

  test "filters by minimum or maximum price alone" do
    assert_equal [ @hoodie ], Product.filtered_by(min_price: "40").to_a
    assert_equal [ @cap ], Product.filtered_by(max_price: "25").to_a
  end

  test "ignores an invalid price filter" do
    assert_equal 3, Product.filtered_by(min_price: "abc").to_a.size
  end

  test "average rating" do
    assert_nil @hoodie.average_rating
    @hoodie.reviews.create!(user: create_user(name: "One"), rating: 5, comment: "Great hoodie")
    @hoodie.reviews.create!(user: create_user(name: "Two"), rating: 2, comment: "Too big")
    assert_equal 3.5, @hoodie.reload.average_rating
  end

  test "cannot delete a product that was ordered" do
    create_order_for(create_user, @hoodie)
    assert_no_difference("Product.count") { @hoodie.destroy }
    assert @hoodie.errors[:base].any?
  end

  test "deleting a product removes it from carts" do
    cart = Cart.create!
    cart.add_product(@cap).save!
    assert_difference("LineItem.count", -1) { @cap.destroy }
  end
end
