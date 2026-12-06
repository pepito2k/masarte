class AddStock < ActiveRecord::Migration[8.1]
  def change
    add_column :products, :stock_quantity, :decimal, precision: 12, scale: 2, null: false, default: 0
    add_column :products, :min_stock, :decimal, precision: 12, scale: 2, null: false, default: 0

    create_table :stock_movements do |t|
      t.references :product, null: false, foreign_key: true
      t.references :order, foreign_key: true
      t.references :user, foreign_key: true
      t.string :kind, null: false
      t.decimal :quantity, precision: 12, scale: 2, null: false
      t.decimal :balance_after, precision: 12, scale: 2
      t.string :notes
      t.timestamps
    end
    add_index :stock_movements, [ :product_id, :created_at ]
  end
end
