# Objetivo diario de ventas y medallas (se calculan, no se guardan).
# La venta del día es la de Reportes: pedidos entregados ese día, con descuentos restados.
class SalesGoal
  MEDALS = {
    "oro" => { label: "Oro", emoji: "🥇" },
    "plata" => { label: "Plata", emoji: "🥈" },
    "bronce" => { label: "Bronce", emoji: "🥉" }
  }.freeze
  WEEKDAYS = { 1 => "Lunes", 2 => "Martes", 3 => "Miércoles", 4 => "Jueves", 5 => "Viernes", 6 => "Sábado", 0 => "Domingo" }.freeze
  DEFAULT_THRESHOLDS = { "oro" => 100, "plata" => 75, "bronce" => 50 }.freeze

  def self.default_goal = Setting[:daily_goal].to_d

  # Objetivo de ese día de la semana; vacío usa el general, 0 es día libre.
  def self.goal_for(date)
    raw = Setting["goal_wday_#{date.wday}"]
    raw.present? ? raw.to_d : default_goal
  end

  def self.thresholds
    DEFAULT_THRESHOLDS.to_h { |medal, default| [ medal, Setting["medal_#{medal}"].presence&.to_d || default.to_d ] }
  end

  def self.configured? = default_goal.positive? || WEEKDAYS.keys.any? { |w| Setting["goal_wday_#{w}"].to_d.positive? }

  def self.sales_by_day(range)
    Order.delivered.where(delivery_date: range).group(:delivery_date).sum(:total)
  end

  def self.medal(amount, goal, thresholds = self.thresholds)
    return nil unless goal.positive?
    pct = amount.to_d / goal * 100
    thresholds.sort_by { |_, v| -v }.find { |_, v| pct >= v }&.first
  end

  # Un día del calendario: venta, objetivo, porcentaje y medalla.
  Day = Struct.new(:date, :sold, :goal, :medal, keyword_init: true) do
    def percent = goal.positive? ? (sold / goal * 100).round : nil
    def day_off? = goal.zero?
  end

  def self.days(range)
    sales = sales_by_day(range)
    t = thresholds
    range.map do |date|
      goal = goal_for(date)
      sold = sales.fetch(date, 0).to_d
      Day.new(date:, sold:, goal:, medal: medal(sold, goal, t))
    end
  end

  def self.today(date = Date.current) = days(date..date).first

  # Días seguidos con medalla. Los días libres no cortan la racha y hoy
  # sólo cuenta si ya tiene medalla (todavía se puede vender).
  def self.streak(today = Date.current, lookback: 365)
    list = days((today - lookback)..today).reverse
    list.shift if list.first&.medal.nil?
    count = 0
    list.each do |day|
      next if day.day_off?
      break unless day.medal
      count += 1
    end
    count
  end

  def self.best_streak(range)
    best = current = 0
    days(range).each do |day|
      next if day.day_off?
      current = day.medal ? current + 1 : 0
      best = [ best, current ].max
    end
    best
  end

  def self.medal_counts(range)
    counts = days(range).filter_map(&:medal).tally
    MEDALS.keys.index_with { |m| counts.fetch(m, 0) }
  end
end
