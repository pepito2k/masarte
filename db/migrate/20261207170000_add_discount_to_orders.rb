class AddDiscountToOrders < ActiveRecord::Migration[8.1]
  def up
    add_column :orders, :subtotal, :decimal, precision: 12, scale: 2, null: false, default: 0
    add_column :orders, :discount_kind, :string, null: false, default: "porcentaje"
    add_column :orders, :discount_value, :decimal, precision: 12, scale: 2, null: false, default: 0
    add_column :orders, :discount_amount, :decimal, precision: 12, scale: 2, null: false, default: 0
    execute "UPDATE orders SET subtotal = total"
  end

  def down
    remove_column :orders, :subtotal
    remove_column :orders, :discount_kind
    remove_column :orders, :discount_value
    remove_column :orders, :discount_amount
  end
end
