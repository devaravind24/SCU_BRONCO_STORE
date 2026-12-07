APPAREL_SIZES = "S, M, L, XL, XXL".freeze

users = [
  { key: :admin, name: "Store Admin", email: "admin@broncostore.com", admin: true },
  { key: :alex, name: "Alex Rivera", email: "alex@scu.edu", admin: false },
  { key: :maya, name: "Maya Chen", email: "maya@scu.edu", admin: false },
  { key: :diego, name: "Diego Ramirez", email: "diego@scu.edu", admin: false },
  { key: :priya, name: "Priya Patel", email: "priya@scu.edu", admin: false },
  { key: :jordan, name: "Jordan Lee", email: "jordan@scu.edu", admin: false },
  { key: :sofia, name: "Sofia Martinez", email: "sofia@scu.edu", admin: false },
  { key: :ethan, name: "Ethan Nguyen", email: "ethan@scu.edu", admin: false },
  { key: :hannah, name: "Hannah Kim", email: "hannah@scu.edu", admin: false },
  { key: :omar, name: "Omar Haddad", email: "omar@scu.edu", admin: false },
  { key: :grace, name: "Grace Thompson", email: "grace@scu.edu", admin: false },
  { key: :lucas, name: "Lucas Silva", email: "lucas@scu.edu", admin: false },
  { key: :ava, name: "Ava Johnson", email: "ava@scu.edu", admin: false }
].to_h do |attributes|
  user = User.find_or_initialize_by(email: attributes[:email])
  user.assign_attributes(attributes.except(:key).merge(password: "password", password_confirmation: "password"))
  user.save!
  [ attributes[:key], user ]
end

catalog = [
  {
    name: "Apparel",
    position: 1,
    description: "Tees, crewnecks, hoodies, polos and jackets in Bronco red, white and grey.",
    products: [
      { name: "Santa Clara Broncos Heritage Classic Crewneck Sweatshirt, Heather Grey", price: 75.98, image: "heritage-classic-crewneck.jpg", sizes: APPAREL_SIZES, featured: true, description: "A heather grey crewneck with a heritage Santa Clara basketball graphic. Soft, easy to layer and made for cool evenings on campus." },
      { name: "Santa Clara Broncos Coastal Color Hoodie, Hazy Days Grey", price: 54.98, image: "coastal-color-hoodie.jpg", sizes: APPAREL_SIZES, featured: true, description: "A relaxed pullover hoodie in a washed grey with the Broncos logo across the chest." },
      { name: "Santa Clara Broncos Nike Bomber Jacket, Black", price: 159.98, image: "nike-bomber-jacket.jpg", sizes: APPAREL_SIZES, featured: true, description: "A black Nike bomber with Broncos detailing. A sharp layer for game nights and cold mornings." },
      { name: "Santa Clara Broncos Peter Millar Buzzer Beater Performance Polo", price: 150.00, image: "peter-millar-jersey-polo.jpg", sizes: APPAREL_SIZES, description: "A performance jersey polo by Peter Millar with a clean Broncos mark, ready for the office or the golf course." },
      { name: "Santa Clara Broncos Nike Replica Basketball Jersey", price: 120.00, image: "nike-replica-jersey.jpg", sizes: APPAREL_SIZES, description: "A Nike replica basketball jersey in Broncos colors for courtside and watch parties." },
      { name: "Santa Clara Broncos #24 Basketball Jersey, White", price: 64.99, image: "basketball-jersey-24.jpg", sizes: APPAREL_SIZES, description: "A white #24 basketball jersey with Santa Clara lettering." },
      { name: "Santa Clara Broncos Nike Basketball Short Sleeve Tee, Team Maroon", price: 40.00, image: "nike-basketball-tee-maroon.jpg", sizes: APPAREL_SIZES, featured: true, description: "A Nike short sleeve tee in team maroon with a Broncos basketball graphic." },
      { name: "Santa Clara Broncos Victory Falls Short Sleeve Tee, Retro Basketball Logo", price: 34.98, image: "victory-falls-retro-tee.jpg", sizes: APPAREL_SIZES, description: "A heather canvas tee with a retro Broncos basketball logo and a soft, worn-in feel." },
      { name: "Santa Clara Broncos EZ Bi-Blend Short Sleeve Tee, Basketball Logo, White", price: 29.98, image: "ez-bi-blend-tee.jpg", sizes: APPAREL_SIZES, description: "A white bi-blend tee with the Broncos basketball logo. Light, soft and easy to wear every day." }
    ]
  },
  {
    name: "Headwear",
    position: 2,
    description: "Caps and trucker hats to top off any Bronco look.",
    products: [
      { name: "Santa Clara Broncos Nike Club Cap, Team Maroon", price: 32.98, image: "nike-club-cap.jpg", featured: true, description: "An adjustable Nike club cap in team maroon with an embroidered Broncos logo." },
      { name: "KenzKustomz Baller Shot Caller Vintage Trucker Hat, Black", price: 38.00, image: "baller-trucker-hat.jpg", description: "A black vintage trucker hat with a playful basketball patch and a mesh back." },
      { name: "KenzKustomz Hoop There It Is Trucker Hat, Tan Vintage", price: 38.00, image: "hoop-trucker-hat.jpg", description: "A tan vintage trucker hat with a basketball patch. A fun pick for game day." }
    ]
  },
  {
    name: "Gameday",
    position: 3,
    description: "Everything you need to cheer on the Broncos.",
    products: [
      { name: "Santa Clara Broncos Nike Full Size Rubber Basketball, Maroon", price: 33.00, image: "nike-rubber-basketball.jpg", featured: true, description: "A full size Nike rubber basketball in maroon with the Broncos logo, made for indoor and outdoor courts." },
      { name: "Santa Clara Broncos 19in Foam Finger, Red", price: 14.98, image: "foam-finger.jpg", description: "A classic red foam finger for the student section." },
      { name: "Santa Clara Broncos Logo Pom Pom", price: 6.98, image: "logo-pom-pom.jpg", description: "A Broncos pom pom to wave from the stands." },
      { name: "Santa Clara Broncos Basketball Keychain", price: 11.98, image: "basketball-keychain.jpg", description: "A mini basketball keychain with Broncos branding." }
    ]
  },
  {
    name: "Gifts",
    position: 4,
    description: "Thoughtful Santa Clara gifts for graduates, families and alumni.",
    products: [
      { name: "Santa Clara de Asis Mission Watercolor Art Print", price: 29.98, image: "mission-watercolor-print.jpg", featured: true, description: "A watercolor art print of the Mission Santa Clara de Asis, the heart of campus." },
      { name: "Santa Clara University Pro-Weave Sweatshirt Blanket, Gray", price: 55.98, image: "sweatshirt-blanket-gray.jpg", description: "A cozy grey blanket made from sweatshirt fabric with Santa Clara University lettering." },
      { name: "Santa Clara Broncos Bogg Bag, Medium, Gray", price: 90.00, image: "bogg-bag-medium.jpg", description: "A medium Bogg bag in grey with Broncos branding. Waterproof and easy to wipe clean." },
      { name: "Santa Clara Broncos Shortie Horse Plush", price: 16.98, image: "shortie-horse-plush.jpg", description: "A soft, cuddly horse plush in Broncos style." },
      { name: "Santa Clara University Alumni Everyday Tote, Gray", price: 26.98, image: "alumni-everyday-tote.jpg", description: "A grey everyday tote with Santa Clara University alumni lettering." },
      { name: "Santa Clara Broncos Recycled Wooden Keychain", price: 11.98, image: "wooden-keychain.jpg", description: "A keychain made from recycled wood with an engraved Broncos design." }
    ]
  },
  {
    name: "Supplies & Technology",
    position: 5,
    description: "Padfolios, notebooks, pens and desk essentials for every quarter.",
    products: [
      { name: "Santa Clara University CEO Suite Pen, Black", price: 24.98, image: "ceo-suite-pen.jpg", description: "A black executive pen with Santa Clara University branding." },
      { name: "Santa Clara Lamis Standard Padfolio, Gray", price: 39.98, image: "lamis-padfolio-gray.jpg", featured: true, description: "A grey padfolio with a writing pad and pockets for interviews, meetings and career fairs." },
      { name: "Santa Clara Vintage Padfolio, Brown", price: 39.98, image: "vintage-padfolio-brown.jpg", description: "A brown padfolio with a vintage finish and Santa Clara branding." },
      { name: "Santa Clara University Woven Paper Hardback Notebook, White", price: 19.98, image: "woven-hardback-notebook.jpg", description: "A white hardback notebook with a woven paper cover." },
      { name: "Santa Clara Broncos Classic Textured Journal, Black", price: 19.98, image: "textured-journal-black.jpg", description: "A black textured journal for notes, sketches and reflections." },
      { name: "Santa Clara Broncos Spiral Notebook with Stylus Pen, Black", price: 18.98, image: "spiral-notebook-stylus.jpg", description: "A black spiral notebook that comes with a pen that doubles as a stylus." },
      { name: "Santa Clara Broncos Colormax Mouse Pad", price: 16.98, image: "colormax-mouse-pad.jpg", description: "A full color Broncos mouse pad for your desk." },
      { name: "Santa Clara Broncos Bic Clic Grip Pen, White and Gold, 4 Pack", price: 12.98, image: "bic-clic-pens.jpg", description: "Four Bic Clic grip pens in white and gold." },
      { name: "Santa Clara University 1in Vinyl Binder, White", price: 12.98, image: "vinyl-binder-white.jpg", description: "A white one inch vinyl binder with Santa Clara University branding." }
    ]
  },
  {
    name: "Clearance",
    position: 6,
    description: "Last chance favorites at their lowest prices.",
    products: [
      { name: "Santa Clara University Class of 2026 Crewneck Sweatshirt", price: 37.98, image: "class-of-2026-crewneck.jpg", sizes: APPAREL_SIZES, description: "A crewneck celebrating the Class of 2026." },
      { name: "Santa Clara University Classic Bar Fleece Hood", price: 34.98, image: "classic-bar-fleece-hood.jpg", sizes: APPAREL_SIZES, description: "A fleece hoodie with classic bar lettering across the chest." },
      { name: "Santa Clara University Classic Bar Crew Sweatshirt", price: 29.98, image: "classic-bar-crew.jpg", sizes: APPAREL_SIZES, description: "A crew sweatshirt with classic bar lettering." },
      { name: "HydroJug 32oz Sport Bottle", price: 34.99, image: "hydrojug-sport-bottle.jpg", description: "A 32 ounce HydroJug sport bottle for long study days and workouts." },
      { name: "Santa Clara Broncos 2026-2027 Academic Monthly Planner, Red", price: 14.98, image: "academic-planner-red.jpg", description: "A red monthly planner for the 2026 to 2027 academic year." }
    ]
  }
]

products = {}

catalog.each do |data|
  category = Category.find_or_initialize_by(name: data[:name])
  category.update!(description: data[:description], position: data[:position])

  data[:products].each_with_index do |attributes, index|
    product = Product.find_or_initialize_by(name: attributes[:name])
    image = attributes[:image] if Product.image_choices.include?(attributes[:image])
    product.assign_attributes(attributes.merge(category: category, image: image, featured: attributes.fetch(:featured, false)))
    product.created_at ||= (catalog.index(data) * 10 + index).days.ago
    product.save!
    products[attributes[:image]] = product
  end
end

reviews = [
  [ :alex, "heritage-classic-crewneck.jpg", 5, "The softest crewneck I own. The heather grey goes with everything and the graphic still looks new after many washes." ],
  [ :maya, "heritage-classic-crewneck.jpg", 4, "Great quality and a classic look. I sized down for a slimmer fit." ],
  [ :diego, "heritage-classic-crewneck.jpg", 5, "Wore it to every home game this season. Worth it." ],
  [ :priya, "coastal-color-hoodie.jpg", 5, "Super cozy and the washed grey color is beautiful in person." ],
  [ :alex, "coastal-color-hoodie.jpg", 4, "Relaxed fit, perfect for study sessions in the library." ],
  [ :maya, "nike-bomber-jacket.jpg", 5, "Looks sharp and keeps me warm on foggy mornings." ],
  [ :diego, "nike-basketball-tee-maroon.jpg", 4, "Nice fabric and the maroon is a great color." ],
  [ :priya, "nike-club-cap.jpg", 5, "Fits well and the embroidery is clean. My go-to cap." ],
  [ :alex, "nike-club-cap.jpg", 4, "Good everyday cap. The strap adjusts easily." ],
  [ :diego, "nike-rubber-basketball.jpg", 5, "Great grip on the outdoor courts by the dorms." ],
  [ :maya, "mission-watercolor-print.jpg", 5, "Gave this to my parents after graduation and they framed it right away." ],
  [ :priya, "mission-watercolor-print.jpg", 5, "Gorgeous colors. It looks lovely above my desk." ],
  [ :alex, "lamis-padfolio-gray.jpg", 5, "Took it to the career fair and felt very prepared." ],
  [ :diego, "sweatshirt-blanket-gray.jpg", 4, "Warm and soft. Perfect for movie nights in the residence hall." ],
  [ :maya, "foam-finger.jpg", 4, "Big, bright and loud in the best way." ],
  [ :priya, "bogg-bag-medium.jpg", 4, "Holds a lot and wipes clean easily after the beach." ],
  [ :alex, "textured-journal-black.jpg", 5, "Nice paper and a really elegant cover." ],
  [ :diego, "hydrojug-sport-bottle.jpg", 4, "Keeps me drinking water all day. Great clearance find." ]
]

reviews.each do |user_key, image, rating, comment|
  product = products[image]
  next unless product

  review = Review.find_or_initialize_by(user: users[user_key], product: product)
  review.update!(rating: rating, comment: comment)
end

review_comments = {
  "Apparel" => [
    "Great fit and really comfortable.",
    "The fabric feels soft and holds up well after washing.",
    "Love the design. I wear it to every game.",
    "True to size and the colors look just like the photo.",
    "Good quality for the price.",
    "Warm enough for foggy mornings on campus."
  ],
  "Headwear" => [
    "Fits well and the logo looks sharp.",
    "Comfortable all day and easy to adjust.",
    "Great hat for game days.",
    "Nice quality stitching.",
    "Looks even better in person.",
    "My go-to hat this quarter."
  ],
  "Gameday" => [
    "Perfect for the student section.",
    "Brought it to the last home game and loved it.",
    "Fun and great quality.",
    "Exactly what I needed for game day.",
    "Great gift for a Broncos fan.",
    "Bright, bold and fun."
  ],
  "Gifts" => [
    "Made a wonderful gift for my family.",
    "Beautiful quality and nicely made.",
    "My parents loved it.",
    "A great keepsake from campus.",
    "Really cute and well made.",
    "Perfect graduation gift."
  ],
  "Supplies & Technology" => [
    "Great for lectures and late night studying.",
    "Feels sturdy and looks professional.",
    "Very useful for my classes.",
    "Nice quality and a great price.",
    "Took it to an interview and felt prepared.",
    "Exactly what I needed this quarter."
  ],
  "Clearance" => [
    "Great deal for the quality.",
    "Glad I grabbed this before it was gone.",
    "Excellent value.",
    "Good quality at a clearance price.",
    "Happy with this purchase.",
    "Works great and was a steal."
  ]
}

ratings = [ 5, 4, 5, 5, 4, 3, 5, 4 ]
shoppers = users.except(:admin).values

products.values.each_with_index do |product, index|
  wanted = 2 + (index % 3)
  comments = review_comments.fetch(product.category.name, review_comments["Apparel"])
  offset = 0

  while product.reviews.count < wanted && offset < shoppers.size
    reviewer = shoppers[(index + offset * 5) % shoppers.size]
    offset += 1
    next if product.reviews.exists?(user: reviewer)

    position = product.reviews.count
    product.reviews.create!(
      user: reviewer,
      rating: ratings[(index + position) % ratings.size],
      comment: comments[(index * 3 + position) % comments.size],
      created_at: (index + position * 4 + 1).days.ago
    )
  end
end

favorites = {
  alex: [ "nike-bomber-jacket.jpg", "bogg-bag-medium.jpg", "mission-watercolor-print.jpg" ],
  maya: [ "coastal-color-hoodie.jpg", "lamis-padfolio-gray.jpg" ],
  diego: [ "nike-replica-jersey.jpg", "baller-trucker-hat.jpg" ],
  priya: [ "sweatshirt-blanket-gray.jpg", "nike-club-cap.jpg" ]
}

favorites.each do |user_key, images|
  images.each do |image|
    product = products[image]
    Favorite.find_or_create_by!(user: users[user_key], product: product) if product
  end
end

orders = [
  [ :alex, "Delivered", "Credit card", 24, [ [ "heritage-classic-crewneck.jpg", 1, "M" ], [ "nike-club-cap.jpg", 1, nil ] ] ],
  [ :alex, "Shipped", "Credit card", 5, [ [ "lamis-padfolio-gray.jpg", 1, nil ], [ "textured-journal-black.jpg", 2, nil ] ] ],
  [ :maya, "Pending", "Check", 2, [ [ "nike-bomber-jacket.jpg", 1, "S" ], [ "mission-watercolor-print.jpg", 1, nil ] ] ],
  [ :diego, "Delivered", "Purchase order", 18, [ [ "nike-rubber-basketball.jpg", 1, nil ], [ "foam-finger.jpg", 2, nil ], [ "nike-basketball-tee-maroon.jpg", 1, "L" ] ] ],
  [ :priya, "Pending", "Credit card", 1, [ [ "coastal-color-hoodie.jpg", 1, "M" ], [ "bogg-bag-medium.jpg", 1, nil ] ] ]
]

orders.group_by(&:first).each do |user_key, user_orders|
  user = users[user_key]
  next if user.orders.exists?

  user_orders.each do |_, status, pay_type, days_ago, items|
    order = user.orders.build(
      name: user.name,
      email: user.email,
      address: "500 El Camino Real, Santa Clara, CA 95053",
      pay_type: pay_type,
      status: status,
      created_at: days_ago.days.ago
    )

    items.each do |image, quantity, size|
      product = products[image]
      next unless product

      order.line_items.build(product: product, quantity: quantity, size: (size if product.sized?), price: product.price)
    end

    order.save! if order.line_items.any?
  end
end

puts "Seeded #{User.count} users, #{Category.count} categories, #{Product.count} products, #{Review.count} reviews, #{Favorite.count} favorites and #{Order.count} orders."
