class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.string :name, null: false
      t.text :address, null: false
      t.string :email, null: false
      t.string :pay_type, null: false
      t.string :status, null: false, default: "Pending"
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
