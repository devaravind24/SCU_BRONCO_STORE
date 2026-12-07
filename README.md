# SCU Bronco Store

Aravind Nanneboina · SCU ID: 07700025864

## Project Description

SCU Bronco Store is a Ruby on Rails web application that reimagines the Santa Clara University campus store as a modern online storefront. The project follows Option A of the assignment: it extends the online store developed in class (Product, Cart, LineItem, Order and an administrative user) with user accounts, user-owned order history, product reviews, a wishlist, product categories with filtering and apparel sizes.

The application is built with Rails 8.1, SQLite and server-rendered ERB views styled with a single stylesheet. Authentication uses `has_secure_password` with Rails sessions. The catalog contains 36 Santa Clara products whose photographs are stored locally in `app/assets/images/products`.

The application is a concept prototype. It is not the official Santa Clara University campus store and no payments are processed.

## Main Features

### Required Features (Option A)

1. **Add to Cart on the product detail page.** Each product page (`/products/:id`) provides a size selector for apparel, a quantity field and an **Add to Cart** button. Adding a product that is already in the cart in the same size increases its quantity, while each size is kept as a separate line. The cart page allows the user to update quantities, remove items or empty the cart.
2. **User accounts.** Users can sign up, log in and log out. Sessions persist across requests through Rails sessions. Passwords are stored as bcrypt digests through `has_secure_password`. The helpers `current_user`, `logged_in?` and `admin?` are available to every controller and view.
3. **User order history.** Checkout requires a logged-in user and every new order belongs to that user. A user can view only their own orders at `/orders`. A request for another user's order is redirected with the message "You can only view your own orders." An administrator can view every order, filter orders by status, update an order's status and delete orders.
4. **Additional major features.** All three features from the extension menu are implemented.
   - **Product Reviews.** A logged-in user can write a review with a rating from 1 to 5 and a comment. The product page displays every review together with the average rating. A user can edit or delete only their own reviews and may review each product once. An administrator may delete any review.
   - **Wishlist / Favorites.** A logged-in user can add products to a wishlist, remove them and view the list at `/favorites`. A user cannot view or modify another user's wishlist.
   - **Product Categories and Filtering.** Every product belongs to a category: Apparel, Headwear, Gameday, Gifts, Supplies & Technology or Clearance. Administrators can create, edit, reorder and delete categories. Users can browse by category from the navigation bar and filter the product index by keyword, category and price range with five sort orders.

### General Requirements

| Requirement | Implementation |
| --- | --- |
| 1. Clean interface | Consistent Santa Clara red and gold design with a sticky header, search bar, category navigation, product cards with photographs, size selection and a responsive layout for desktop and mobile screens |
| 2. Rails MVC structure | Models in `app/models`, controllers in `app/controllers`, views in `app/views` and routes in `config/routes.rb` |
| 3. CRUD functionality | Products (administrator), Categories (administrator), Reviews (users) and Orders (checkout for users; editing and deletion for administrators) |
| 4. Authentication | `UsersController` for sign up, `SessionsController` for login and logout, `has_secure_password` and `current_user` |
| 5. Authorization | `require_login` and `require_admin` filters with ownership checks in `OrdersController`, `ReviewsController`, `FavoritesController` and `LineItemsController` |
| 6. Validations | Validations on every model; invalid forms are re-rendered with error messages and a `422` status |
| 7. Search or filtering | `Product.filtered_by(params)` combines ActiveRecord scopes for keyword, category, minimum price, maximum price and sort order, for example `/products?q=hoodie&category_id=1&min_price=10&max_price=50&sort=price_low` |
| 8. User interface and navigation | Home page, navigation bar, index pages, show pages, forms for creating and editing records, breadcrumbs and links between related pages |
| 9. Seed data | `db/seeds.rb` creates 13 users, 6 categories, 36 products, 109 reviews, 9 wishlist entries and 5 orders |
| 10. README file | This document |
| 11. Push to GitHub | See [Repository](#repository) |
| 12. Deploy to AWS | See [Deployment](#deployment) |

## Models and Associations

| Model | Fields | Associations |
| --- | --- | --- |
| User | `name`, `email`, `password_digest`, `admin` | `has_secure_password`; `has_many :orders`; `has_many :reviews`; `has_many :favorites`; `has_many :favorite_products, through: :favorites, source: :product` |
| Category | `name`, `description`, `position` | `has_many :products` |
| Product | `name`, `description`, `image`, `price`, `sizes`, `featured`, `category_id` | `belongs_to :category`; `has_many :line_items`; `has_many :reviews`; `has_many :favorites` |
| Cart | | `has_many :line_items` |
| LineItem | `product_id`, `cart_id`, `order_id`, `size`, `quantity`, `price` | `belongs_to :product`; `belongs_to :cart` (optional); `belongs_to :order` (optional) |
| Order | `name`, `address`, `email`, `pay_type`, `status`, `user_id` | `belongs_to :user`; `has_many :line_items` |
| Review | `rating`, `comment`, `user_id`, `product_id` | `belongs_to :user`; `belongs_to :product` |
| Favorite | `user_id`, `product_id` | `belongs_to :user`; `belongs_to :product` |

**From cart to order.** The identifier of the current cart is stored in `session[:cart_id]`. **Add to Cart** creates or updates a `LineItem` in that cart. At checkout `Order#add_line_items_from_cart` transfers each line item from the cart to the new order, the order is saved for `current_user` and the empty cart is destroyed.

### Validations

- **User:** name is required; email is required, unique without regard to case and well formed; password has at least 6 characters.
- **Category:** name is required and unique; description has at most 300 characters; position is a non-negative whole number.
- **Product:** name is required and unique; description is required; price is at least $0.01; the photograph must be a file in `app/assets/images/products`; sizes must be a comma separated list.
- **LineItem:** quantity is a whole number from 1 to 99; a size is required for sized products and must be one of the sizes offered.
- **Order:** name, address and email are required; email is well formed; payment type and status must be values from their defined lists.
- **Review:** rating is between 1 and 5; comment has 3 to 1000 characters; each user may review a product once.
- **Favorite:** a product may appear only once in each user's wishlist.

### Pages and Routes

| Page | URL | Access |
| --- | --- | --- |
| Home | `/` | Everyone |
| Product index with search and filters | `/products` | Everyone |
| Product detail with Add to Cart and reviews | `/products/:id` | Everyone |
| New and edit product | `/products/new`, `/products/:id/edit` | Administrator |
| Categories | `/categories`, `/categories/:id` | Everyone |
| New and edit category | `/categories/new`, `/categories/:id/edit` | Administrator |
| Cart | `/cart` | Everyone |
| Checkout | `/orders/new` | Logged-in users |
| Order history and order detail | `/orders`, `/orders/:id` | Order owner; administrator for all orders |
| Edit order status | `/orders/:id/edit` | Administrator |
| Edit review | `/products/:product_id/reviews/:id/edit` | Review owner |
| My reviews | `/reviews` | Logged-in users |
| Wishlist | `/favorites` | Logged-in users |
| Account | `/account` | Logged-in users |
| Sign up and log in | `/signup`, `/login` | Visitors |

## How to Run the Application

**Prerequisites:** Ruby 3.2 or newer, Bundler and SQLite 3. The application was developed and tested with Ruby 4.0.7 and Rails 8.1.4.

```
cd SCU_BRONCO_STORE
chmod +x bin/rails bin/rake
bundle config set --local path vendor/bundle
bundle install
bin/rails db:migrate
bin/rails db:seed
bin/rails server
```

Open http://127.0.0.1:3000 in a browser.

To run the test suite:

```
bin/rails test
```

The suite contains 63 model and integration tests covering sign up, login, logout, session persistence, Add to Cart, checkout, order ownership, administrator permissions, reviews, the wishlist, categories and product filtering.

To reset the database to the original sample data:

```
bin/rails db:reset
```

## How to Log In

| Role | Email | Password |
| --- | --- | --- |
| Administrator | `admin@broncostore.com` | `password` |
| User | `alex@scu.edu` | `password` |
| User | `maya@scu.edu` | `password` |
| User | `diego@scu.edu` | `password` |
| User | `priya@scu.edu` | `password` |

Eight additional sample users (`jordan`, `sofia`, `ethan`, `hannah`, `omar`, `grace`, `lucas` and `ava`, each with the domain `@scu.edu`) share the same password. New accounts can be created with **Sign up**.

## Screenshots

### Home page
![Home page](screenshots/01-home.jpg)

### Product index with filters
![Product index with filters](screenshots/02-shop-filter.jpg)

### Product detail with size selection
![Product detail with size selection](screenshots/03-product.jpg)

### Shopping cart
![Shopping cart](screenshots/04-bag.jpg)

### Order history
![Order history](screenshots/05-order-history.jpg)

### Administrator view of all orders
![Administrator view of all orders](screenshots/06-admin-orders.jpg)

### Wishlist
![Wishlist](screenshots/07-wishlist.jpg)

### User reviews
![User reviews](screenshots/08-my-reviews.jpg)

### Order confirmation
![Order confirmation](screenshots/09-order-confirmation.jpg)

### Test results
![Test results](screenshots/10-tests.jpg)

## Known Limitations

- Payments are not processed; the selected payment type is recorded with the order only.
- Inventory and stock levels are not tracked.
- Product photographs are selected from the files in `app/assets/images/products`. A product without a photograph displays a placeholder with its initials.
- Administrator accounts are created through `db/seeds.rb` or the Rails console; the interface does not provide a way to promote a user to administrator.
- Password reset by email is not supported.
- SQLite is used in every environment, which suits a demonstration but not a high-traffic production deployment.

## Repository

GitHub: https://github.com/devaravind24/SCU_BRONCO_STORE

## Deployment

Live application: http://3.131.46.136:3000

The application is deployed on an Amazon EC2 `t3.micro` instance running Amazon Linux 2023 in the US East (Ohio) region. The instance security group allows inbound traffic on port 3000 and an Elastic IP address keeps the public address constant.

The instance is provisioned at launch with the following user data script. It installs Ruby and the build tools, clones this repository, installs the gems, creates and seeds the database and runs the application as a `systemd` service on port 3000.

```
#!/bin/bash
dnf install -y ruby ruby-devel gcc make libyaml-devel git
gem install bundler --no-document
sudo -u ec2-user git clone https://github.com/devaravind24/SCU_BRONCO_STORE.git /home/ec2-user/SCU_BRONCO_STORE
sudo -u ec2-user bash -lc 'cd ~/SCU_BRONCO_STORE && bundle config set --local path vendor/bundle && bundle install && bin/rails db:migrate && bin/rails db:seed'
cat > /etc/systemd/system/bronco-store.service <<'UNIT'
[Unit]
Description=SCU Bronco Store
After=network.target
[Service]
User=ec2-user
WorkingDirectory=/home/ec2-user/SCU_BRONCO_STORE
Environment=HOME=/home/ec2-user
ExecStartPre=/bin/rm -f tmp/pids/server.pid
ExecStart=/home/ec2-user/SCU_BRONCO_STORE/bin/rails server -b 0.0.0.0 -p 3000
Restart=always
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now bronco-store
```
