class CreateQuotes < ActiveRecord::Migration[8.1]
  def change
    create_table :quotes do |t|
      t.references :client, foreign_key: true
      t.string :prospect_name
      t.string :prospect_phone
      t.date :issued_on, null: false
      t.date :valid_until
      t.string :status, null: false, default: "abierto"
      t.text :benefits
      t.text :notes
      t.string :discount_kind, null: false, default: "porcentaje"
      t.decimal :discount_value, precision: 12, scale: 2, null: false, default: 0
      t.decimal :discount_amount, precision: 12, scale: 2, null: false, default: 0
      t.decimal :subtotal, precision: 12, scale: 2, null: false, default: 0
      t.decimal :total, precision: 12, scale: 2, null: false, default: 0
      t.references :order, foreign_key: true
      t.string :token, null: false
      t.timestamps
    end
    add_index :quotes, :token, unique: true

    create_table :quote_items do |t|
      t.references :quote, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.decimal :quantity, precision: 10, scale: 2, null: false, default: 0
      t.decimal :bonus_quantity, precision: 10, scale: 2, null: false, default: 0
      t.decimal :unit_price, precision: 12, scale: 2, null: false, default: 0
      t.decimal :list_price, precision: 12, scale: 2, null: false, default: 0
      t.decimal :subtotal, precision: 12, scale: 2, null: false, default: 0
      t.timestamps
    end

    add_column :order_items, :bonus_quantity, :decimal, precision: 10, scale: 2, null: false, default: 0
  end
end
