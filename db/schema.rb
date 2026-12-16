# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_16_050000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "clients", force: :cascade do |t|
    t.string "name", null: false
    t.string "contact_name"
    t.string "phone"
    t.string "email"
    t.string "address"
    t.string "zone"
    t.string "rut"
    t.text "notes"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "latitude", precision: 10, scale: 7
    t.decimal "longitude", precision: 10, scale: 7
    t.integer "location_accuracy"
    t.datetime "located_at"
    t.index ["name"], name: "index_clients_on_name"
  end

  create_table "order_items", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.bigint "product_id", null: false
    t.decimal "quantity", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "unit_price", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "subtotal", precision: 12, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "bonus_quantity", precision: 10, scale: 2, default: "0.0", null: false
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
  end

  create_table "orders", force: :cascade do |t|
    t.bigint "client_id", null: false
    t.string "status", default: "pendiente", null: false
    t.date "delivery_date", null: false
    t.decimal "total", precision: 12, scale: 2, default: "0.0", null: false
    t.datetime "delivered_at"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "subtotal", precision: 12, scale: 2, default: "0.0", null: false
    t.string "discount_kind", default: "porcentaje", null: false
    t.decimal "discount_value", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "discount_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.index ["client_id"], name: "index_orders_on_client_id"
    t.index ["delivery_date"], name: "index_orders_on_delivery_date"
    t.index ["status"], name: "index_orders_on_status"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "client_id", null: false
    t.bigint "order_id"
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.string "payment_method", default: "efectivo", null: false
    t.date "paid_on", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_payments_on_client_id"
    t.index ["order_id"], name: "index_payments_on_order_id"
    t.index ["paid_on"], name: "index_payments_on_paid_on"
  end

  create_table "products", force: :cascade do |t|
    t.string "name", null: false
    t.string "category"
    t.string "unit", default: "unidad", null: false
    t.decimal "price", precision: 12, scale: 2, default: "0.0", null: false
    t.boolean "active", default: true, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "stock_quantity", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "min_stock", precision: 12, scale: 2, default: "0.0", null: false
    t.index ["name"], name: "index_products_on_name", unique: true
  end

  create_table "quote_items", force: :cascade do |t|
    t.bigint "quote_id", null: false
    t.bigint "product_id", null: false
    t.decimal "quantity", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "bonus_quantity", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "unit_price", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "list_price", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "subtotal", precision: 12, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_quote_items_on_product_id"
    t.index ["quote_id"], name: "index_quote_items_on_quote_id"
  end

  create_table "quotes", force: :cascade do |t|
    t.bigint "client_id"
    t.string "prospect_name"
    t.string "prospect_phone"
    t.date "issued_on", null: false
    t.date "valid_until"
    t.string "status", default: "abierto", null: false
    t.text "benefits"
    t.text "notes"
    t.string "discount_kind", default: "porcentaje", null: false
    t.decimal "discount_value", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "discount_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "subtotal", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "total", precision: 12, scale: 2, default: "0.0", null: false
    t.bigint "order_id"
    t.string "token", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_quotes_on_client_id"
    t.index ["order_id"], name: "index_quotes_on_order_id"
    t.index ["token"], name: "index_quotes_on_token", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "settings", force: :cascade do |t|
    t.string "key", null: false
    t.text "value"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_settings_on_key", unique: true
  end

  create_table "stock_movements", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.bigint "order_id"
    t.bigint "user_id"
    t.string "kind", null: false
    t.decimal "quantity", precision: 12, scale: 2, null: false
    t.decimal "balance_after", precision: 12, scale: 2
    t.string "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_stock_movements_on_order_id"
    t.index ["product_id", "created_at"], name: "index_stock_movements_on_product_id_and_created_at"
    t.index ["product_id"], name: "index_stock_movements_on_product_id"
    t.index ["user_id"], name: "index_stock_movements_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
    t.string "role", default: "editor", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "products"
  add_foreign_key "orders", "clients"
  add_foreign_key "payments", "clients"
  add_foreign_key "payments", "orders"
  add_foreign_key "quote_items", "products"
  add_foreign_key "quote_items", "quotes"
  add_foreign_key "quotes", "clients"
  add_foreign_key "quotes", "orders"
  add_foreign_key "sessions", "users"
  add_foreign_key "stock_movements", "orders"
  add_foreign_key "stock_movements", "products"
  add_foreign_key "stock_movements", "users"
end
