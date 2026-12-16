require "test_helper"

class QuoteTest < ActiveSupport::TestCase
  setup do
    @client = Client.create!(name: "Almacén de prueba")
    @bread = Product.create!(name: "Pan de prueba", price: 100, unit: Product::UNITS.keys.first, stock_quantity: 50)
    @cake = Product.create!(name: "Torta de prueba", price: 500, unit: Product::UNITS.keys.first, stock_quantity: 10)
  end

  def build_quote(**attrs)
    Quote.new(client: @client, issued_on: Date.current, **attrs).tap do |q|
      q.items.build(product: @bread, quantity: 10, bonus_quantity: 2, unit_price: 80)
      q.items.build(product: @cake, quantity: 1, unit_price: "")
    end
  end

  test "calcula precio especial, bonificaciones, descuento y ahorro" do
    quote = build_quote(discount_kind: "porcentaje", discount_value: "10")
    assert quote.save, quote.errors.full_messages.to_sentence
    assert_equal 1300, quote.subtotal # 10 x 80 + 1 x 500 (sin precio especial queda el de lista)
    assert_equal 130, quote.discount_amount
    assert_equal 1170, quote.total
    # Lista: 12 panes x 100 + 1 torta x 500 = 1700
    assert_equal 1700 - 1170, quote.savings
    assert quote.token.present?
  end

  test "necesita un cliente o un nombre" do
    quote = build_quote
    quote.client = nil
    assert_not quote.valid?
    quote.prospect_name = "Café nuevo"
    assert quote.valid?
  end

  test "pasar a pedido copia productos, precios, bonificaciones y descuento" do
    quote = build_quote(discount_kind: "monto", discount_value: "100", benefits: "Envío sin costo")
    quote.save!
    order = quote.convert_to_order!(delivery_date: Date.tomorrow)

    assert order.persisted?
    assert quote.reload.convertido?
    assert_equal order, quote.order
    bread = order.items.find_by(product: @bread)
    assert_equal [ 10, 2, 80 ], [ bread.quantity, bread.bonus_quantity, bread.unit_price ]
    assert_equal quote.total, order.total
    assert_includes order.notes, "Envío sin costo"
  end

  test "al entregar, el stock baja también por las unidades bonificadas" do
    quote = build_quote
    quote.save!
    quote.convert_to_order!(delivery_date: Date.current).deliver!
    assert_equal 38, @bread.reload.stock_quantity
  end
end
