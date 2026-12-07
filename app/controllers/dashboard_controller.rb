class DashboardController < ApplicationController
  def show
    @today = Date.current
    @todays_orders = Order.for_day(@today).not_cancelled.includes(:client)
                          .order(Arel.sql("CASE orders.status WHEN 'pendiente' THEN 0 ELSE 1 END"), :id)
    @pending_today = @todays_orders.count(&:pendiente?)
    @todays_total = @todays_orders.sum(&:total)
    @late_orders = Order.pending.where(delivery_date: ...@today).includes(:client).order(:delivery_date)

    balances = Client.balances
    @receivable = balances.values.select(&:positive?).sum
    @debtors = Client.where(id: balances.select { |_, v| v.positive? }.keys)
                     .sort_by { |c| -balances[c.id] }.first(5)
    @balances = balances
    @debtors_count = balances.count { |_, v| v.positive? }

    month = @today.all_month
    @collected_month = Payment.where(paid_on: month).sum(:amount)
    @sold_month = Order.delivered.where(delivery_date: month).sum(:total)
    @recent_payments = Payment.recent.includes(:client).limit(5)
    @goal_day = SalesGoal.today(@today) if SalesGoal.configured?
    @streak = SalesGoal.streak(@today) if @goal_day
    @thresholds = SalesGoal.thresholds
    @low_stock = Product.low_stock.order(:stock_quantity).limit(6)
  end
end
