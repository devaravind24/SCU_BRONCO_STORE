class AddCatalogDetails < ActiveRecord::Migration[8.0]
  def change
    rename_column :products, :image_url, :image
    add_column :products, :sizes, :string
    add_column :products, :featured, :boolean, null: false, default: false
    add_column :categories, :position, :integer, null: false, default: 0
    add_column :line_items, :size, :string
  end
end
