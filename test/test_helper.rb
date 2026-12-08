ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

class ActiveSupport::TestCase
  def build_order(**attrs)
    client = Client.create!(name: "Almacén de prueba")
    product = Product.create!(name: "Pan de prueba #{SecureRandom.hex(3)}", price: 100, unit: Product::UNITS.keys.first)
    Order.new(client: client, delivery_date: Date.current,
              items_attributes: [ { product_id: product.id, quantity: 2, unit_price: 100 } ], **attrs)
  end
end
