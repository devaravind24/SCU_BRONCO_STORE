ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    PASSWORD = "secret123".freeze

    def create_user(name: "Test User", email: nil, admin: false)
      User.create!(
        name: name,
        email: email || "#{name.parameterize}-#{SecureRandom.hex(3)}@example.com",
        password: PASSWORD,
        password_confirmation: PASSWORD,
        admin: admin
      )
    end

    def create_category(name: "Apparel")
      Category.create!(name: name, description: "#{name} for Broncos")
    end

    def create_product(name: "Bronco Hoodie", price: 50, category: nil, description: "A warm hoodie")
      Product.create!(name: name, price: price, description: description, category: category || create_category(name: "Category #{SecureRandom.hex(3)}"))
    end

    def create_order_for(user, product, quantity: 1)
      order = user.orders.build(name: user.name, email: user.email, address: "500 El Camino Real", pay_type: "Credit card")
      order.line_items.build(product: product, quantity: quantity, price: product.price)
      order.save!
      order
    end
  end
end

module ActionDispatch
  class IntegrationTest
    def log_in_as(user)
      post login_path, params: { email: user.email, password: ActiveSupport::TestCase::PASSWORD }
    end
  end
end
