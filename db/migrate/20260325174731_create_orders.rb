class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.string :customer_name
      t.string :product
      t.integer :quantity
      t.decimal :unit_price
      t.string :status
      t.datetime :ordered_at

      t.timestamps
    end
  end
end
