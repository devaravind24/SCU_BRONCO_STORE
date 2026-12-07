module ApplicationHelper
  def nav_link(label, path, active, **options)
    link_to label, path, class: [ "nav-link", options[:class], ("is-active" if active) ], aria: { current: (active ? "page" : nil) }
  end

  def price(amount)
    number_to_currency(amount || 0)
  end

  def stars(rating, size: nil)
    filled = rating.to_f.round
    content_tag :span, class: [ "stars", ("stars-#{size}" if size) ], aria: { label: "#{rating} out of 5 stars" }, role: "img" do
      safe_join((1..5).map { |i| content_tag(:span, "★", class: (i <= filled ? "star is-on" : "star")) })
    end
  end

  def rating_summary(product)
    average = product.average_rating
    count = product.rated_reviews.size

    if average
      safe_join([ stars(average), content_tag(:span, "#{average} · #{pluralize(count, 'review')}", class: "rating-text") ], " ")
    else
      content_tag :span, "No reviews yet", class: "rating-text muted"
    end
  end

  def product_image(product, variant: :card)
    classes = [ "product-media", "product-media-#{variant}" ]
    path = product.image_path_for_view

    content_tag :div, class: classes do
      if path
        image_tag(path, alt: product.name, class: "product-photo", loading: (variant == :large ? "eager" : "lazy"))
      else
        content_tag(:span, product_initials(product), class: "product-initials")
      end
    end
  end

  def product_initials(product)
    product.name.to_s.split.reject { |word| word =~ /\A(Santa|Clara|Broncos|University)\z/ }.first(2).map { |word| word[0] }.join.upcase
  end

  def category_filter_path(category_id)
    filters = request.query_parameters.slice("q", "min_price", "max_price", "sort").compact_blank
    filters["category_id"] = category_id if category_id.present?
    products_path(filters)
  end

  def order_status_badge(order)
    tone = {
      "Pending" => "badge-gold",
      "Shipped" => "badge-blue",
      "Delivered" => "badge-green",
      "Cancelled" => "badge-red"
    }.fetch(order.status, "badge-gold")

    content_tag :span, order.status, class: [ "badge", tone ]
  end

  def order_number(order)
    "##{order.id.to_s.rjust(5, '0')}"
  end

  def item_label(item)
    item.size.present? ? "Size #{item.size}" : nil
  end
end
