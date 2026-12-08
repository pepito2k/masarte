require "test_helper"

class OrderTest < ActiveSupport::TestCase
  test "un descuento vacío del formulario es sin descuento" do
    order = build_order(discount_kind: "porcentaje", discount_value: "")
    assert order.save, order.errors.full_messages.to_sentence
    assert_equal 0, order.discount_value
    assert_equal 200, order.total
  end

  test "sin tipo ni valor de descuento también se guarda" do
    order = build_order(discount_kind: "", discount_value: nil)
    assert order.save, order.errors.full_messages.to_sentence
    assert_equal 200, order.total
  end

  test "aplica un descuento en porcentaje" do
    order = build_order(discount_kind: "porcentaje", discount_value: "10")
    assert order.save
    assert_equal 20, order.discount_amount
    assert_equal 180, order.total
  end

  test "aplica un descuento en monto" do
    order = build_order(discount_kind: "monto", discount_value: "50")
    assert order.save
    assert_equal 150, order.total
  end

  test "rechaza más de 100% o un monto mayor al subtotal" do
    assert_not build_order(discount_kind: "porcentaje", discount_value: "120").valid?
    assert_not build_order(discount_kind: "monto", discount_value: "500").valid?
  end
end
