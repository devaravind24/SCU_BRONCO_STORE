class CreateLineItems < ActiveRecord::Migration[8.0]
  def change
    create_table :line_items do |t|
      t.references :product, null: false, foreign_key: true
      t.references :cart, foreign_key: true
      t.references :order, foreign_key: true
      t.integer :quantity, null: false, default: 1
      t.decimal :price, precision: 8, scale: 2, null: false, default: 0

      t.timestamps
    end
  end
end
