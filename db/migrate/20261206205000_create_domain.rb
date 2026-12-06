class CreateDomain < ActiveRecord::Migration[8.1]
  def change
    create_table :clients do |t|
      t.string :name, null: false
      t.string :contact_name
      t.string :phone
      t.string :email
      t.string :address
      t.string :zone
      t.string :rut
      t.text :notes
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :clients, :name

    create_table :products do |t|
      t.string :name, null: false
      t.string :category
      t.string :unit, null: false, default: "unidad"
      t.decimal :price, precision: 12, scale: 2, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :products, :name, unique: true

    create_table :orders do |t|
      t.references :client, null: false, foreign_key: true
      t.string :status, null: false, default: "pendiente"
      t.date :delivery_date, null: false
      t.decimal :total, precision: 12, scale: 2, null: false, default: 0
      t.datetime :delivered_at
      t.text :notes
      t.timestamps
    end
    add_index :orders, :delivery_date
    add_index :orders, :status

    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.decimal :quantity, precision: 10, scale: 2, null: false, default: 0
      t.decimal :unit_price, precision: 12, scale: 2, null: false, default: 0
      t.decimal :subtotal, precision: 12, scale: 2, null: false, default: 0
      t.timestamps
    end

    create_table :payments do |t|
      t.references :client, null: false, foreign_key: true
      t.references :order, foreign_key: true
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.string :payment_method, null: false, default: "efectivo"
      t.date :paid_on, null: false
      t.text :notes
      t.timestamps
    end
    add_index :payments, :paid_on
  end
end
