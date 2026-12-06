# Catálogo base tomado de la lista de precios de Masarte.
# Los precios quedan en 0 en producción para cargarlos desde la app.
CATALOG = [
  [ "Galletas", "kg", [
    [ "Marina con sal", 290 ], [ "Marina sin sal", 290 ], [ "Malteada con sal", 310 ], [ "Malteada sin sal", 310 ],
    [ "Salvado", 320 ], [ "Glisines con sal", 340 ], [ "Glisines sin sal", 340 ], [ "Glisines de salvado", 360 ]
  ] ],
  [ "Dulces", "unidad", [
    [ "Ojitos", 45 ], [ "Alfajores", 55 ], [ "Pastafrola", 380 ], [ "Plantillas", 260 ], [ "Pan dulce", 420 ], [ "Budines", 290 ]
  ] ],
  [ "Salados", "unidad", [
    [ "Pizzeta", 70 ], [ "Sandwich", 95 ], [ "Torta jamón y queso", 450 ], [ "Pascualina", 480 ], [ "Pebetes", 40 ], [ "Milanesa", 160 ]
  ] ]
].freeze

demo = Rails.env.development?

CATALOG.each do |category, unit, items|
  items.each_with_index do |(name, price), index|
    Product.find_or_create_by!(name: name) do |p|
      p.category = category
      p.unit = unit
      p.position = index
      p.price = demo ? price : 0
    end
  end
end

if demo && StockMovement.none?
  Product.find_each do |p|
    p.update!(min_stock: p.unit == "kg" ? 10 : 30)
    p.move_stock!(p.unit == "kg" ? rand(30..80) : rand(110..320), kind: "entrada", notes: "Stock inicial")
  end
end

admin_email = ENV.fetch("ADMIN_EMAIL", "admin@masarte.uy")
admin_password = ENV["ADMIN_PASSWORD"] || (demo ? "masarte123" : nil)
if admin_password && !User.exists?(email_address: admin_email)
  User.create!(name: "Administrador", email_address: admin_email, password: admin_password)
  puts "Usuario creado: #{admin_email}"
end

return unless demo && Client.none?

clients = [
  [ "Almacén La Esquina", "Marta", "099 123 456", "Av. Italia 3456", "Malvín" ],
  [ "Panadería Don Julio", "Julio", "098 765 432", "Bvar. Artigas 1200", "Tres Cruces" ],
  [ "Autoservice El Sol", "Laura", "094 222 333", "8 de Octubre 2810", "La Blanqueada" ],
  [ "Kiosco Las Flores", "Diego", "091 555 777", "Rivera 4021", "Buceo" ],
  [ "Minimercado Pocitos", "Ana", "092 444 111", "Benito Blanco 870", "Pocitos" ],
  [ "Cantina Liceo 14", "Rosa", "093 888 999", "Larrañaga 3200", "Larrañaga" ]
].map do |name, contact, phone, address, zone|
  Client.create!(name: name, contact_name: contact, phone: phone, address: address, zone: zone)
end

products = Product.all.to_a
today = Date.current
srand(42)
(-12..2).each do |offset|
  date = today + offset
  next if date.sunday?
  clients.sample(rand(2..4)).each do |client|
    order = client.orders.new(delivery_date: date)
    products.sample(rand(2..5)).each { |p| order.items.build(product: p, quantity: p.unit == "kg" ? rand(1..5) : rand(6..24)) }
    order.save!
    next if offset >= 0
    order.deliver!
    order.update_columns(delivered_at: date.to_time + 10.hours)
    if rand < 0.7
      order.payments.create!(client: client, amount: order.total, paid_on: date, payment_method: %w[efectivo efectivo transferencia].sample)
    end
  end
end
puts "Datos de ejemplo cargados."
