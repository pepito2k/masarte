namespace :masarte do
  desc "Lista (o borra con CONFIRMAR=1) los productos de ejemplo que los seeds crearon en producción y nunca se usaron"
  task limpiar_productos_de_ejemplo: :environment do
    load Rails.root.join("db/seeds_catalog.rb") unless defined?(CATALOG)
    names = CATALOG.flat_map { |_, _, items| items.map(&:first) }

    candidates = Product.where(name: names)
    unused = candidates.where.missing(:order_items).where.missing(:stock_movements)
                       .where(price: 0, stock_quantity: 0)
    kept = candidates.where.not(id: unused.select(:id))

    puts "Productos de ejemplo sin uso (#{unused.count}):"
    unused.order(:category, :name).each { |p| puts "  - #{p.name} (#{p.category})" }
    if kept.any?
      puts "Se dejan porque tienen precio, stock, pedidos o movimientos (#{kept.count}):"
      kept.order(:name).each { |p| puts "  - #{p.name}" }
    end

    if ENV["CONFIRMAR"] == "1"
      count = unused.destroy_all.size
      puts "Borrados #{count} productos."
    else
      puts "Nada borrado. Para borrarlos: bin/rails masarte:limpiar_productos_de_ejemplo CONFIRMAR=1"
    end
  end
end
