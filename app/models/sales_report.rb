# Ventas de un período: pedidos entregados según su fecha de entrega.
class SalesReport
  PERIODS = {
    "hoy" => "Hoy",
    "semana" => "Esta semana",
    "mes" => "Este mes",
    "mes_anterior" => "Mes anterior",
    "rango" => "Rango"
  }.freeze

  attr_reader :period, :range

  def initialize(period: nil, from: nil, to: nil, today: Date.current)
    @period = PERIODS.key?(period) ? period : "mes"
    @range =
      case @period
      when "hoy" then today..today
      when "semana" then today.beginning_of_week..today
      when "mes" then today.beginning_of_month..today
      when "mes_anterior" then today.prev_month.all_month
      when "rango"
        from = (Date.parse(from.to_s) rescue today.beginning_of_month)
        to = (Date.parse(to.to_s) rescue today)
        from, to = to, from if from > to
        from..to
      end
  end

  def from = range.begin
  def to = range.end
  def days = (to - from).to_i + 1

  def previous
    @previous ||= SalesReport.new(period: "rango", from: from - days, to: from - 1)
  end

  def orders
    Order.delivered.where(delivery_date: range)
  end

  def sold = @sold ||= orders.sum(:total)
  def orders_count = @orders_count ||= orders.count
  def discounts = @discounts ||= orders.sum(:discount_amount)
  def average_ticket = orders_count.zero? ? 0 : (sold / orders_count).round(2)
  def collected = @collected ||= Payment.where(paid_on: range).sum(:amount)

  def change_vs_previous
    prev = previous.sold
    return nil if prev.zero?
    ((sold - prev) / prev * 100).round
  end

  def by_day
    totals = orders.group(:delivery_date).sum(:total)
    range.map { |d| [ d, totals.fetch(d, 0) ] }
  end

  # Serie para el gráfico: por día hasta 45 días, si no por mes.
  def chart
    if days <= 45
      by_day.map { |d, v| { label: d.day.to_s, title: I18n.l(d, format: "%a %-d/%-m"), value: v, weekend: d.on_weekend? } }
    else
      by_day.group_by { |d, _| d.beginning_of_month }
            .map { |m, rows| { label: I18n.l(m, format: "%b"), title: I18n.l(m, format: "%B %Y"), value: rows.sum(&:last), weekend: false } }
    end
  end

  # Por producto: cantidades e importes de las líneas (antes de descuentos del pedido).
  def by_product
    OrderItem.joins(:order, :product).merge(orders)
             .group("products.id", "products.name", "products.unit", "products.category")
             .order(Arel.sql("SUM(order_items.subtotal) DESC"))
             .pluck("products.id", "products.name", "products.unit", "products.category",
                    Arel.sql("SUM(order_items.quantity)"), Arel.sql("SUM(order_items.subtotal)"))
             .map { |id, name, unit, category, qty, amount| { id:, name:, unit:, category:, quantity: qty, amount: } }
  end

  def by_category
    by_product.group_by { |p| p[:category].presence || "Sin categoría" }
              .map { |cat, rows| { name: cat, amount: rows.sum { |r| r[:amount] } } }
              .sort_by { |r| -r[:amount] }
  end

  def by_client
    orders.joins(:client).group("clients.id", "clients.name")
          .order(Arel.sql("SUM(orders.total) DESC"))
          .pluck("clients.id", "clients.name", Arel.sql("COUNT(orders.id)"), Arel.sql("SUM(orders.total)"))
          .map { |id, name, count, amount| { id:, name:, count:, amount: } }
  end
end
