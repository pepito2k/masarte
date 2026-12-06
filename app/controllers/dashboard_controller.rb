class DashboardController < ApplicationController
  def show
    @today = Date.current
    @todays_orders = Order.for_day(@today).not_cancelled.includes(:client).order(:status, :id)
    @pending_today = @todays_orders.count(&:pendiente?)
    @todays_total = @todays_orders.sum(&:total)
    @late_orders = Order.pending.where(delivery_date: ...@today).includes(:client).order(:delivery_date)

    balances = Client.balances
    @receivable = balances.values.select(&:positive?).sum
    @debtors = Client.where(id: balances.select { |_, v| v.positive? }.keys)
                     .sort_by { |c| -balances[c.id] }.first(5)
    @balances = balances

    month = @today.all_month
    @collected_month = Payment.where(paid_on: month).sum(:amount)
    @sold_month = Order.delivered.where(delivery_date: month).sum(:total)
    @recent_payments = Payment.recent.includes(:client).limit(5)
    @low_stock = Product.low_stock.order(:stock_quantity).limit(6)
  end
end
