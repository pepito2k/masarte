class PaymentsController < ApplicationController
  before_action :set_payment, only: %i[edit update destroy]

  def index
    @month = parse_date(params[:mes]).beginning_of_month
    @payments = Payment.where(paid_on: @month.all_month).recent.includes(:client, :order)
    @total = @payments.sum(&:amount)
    @by_method = @payments.group_by(&:payment_method).transform_values { |ps| ps.sum(&:amount) }
  end

  def new
    client = Client.find_by(id: params[:cliente])
    order = Order.find_by(id: params[:pedido])
    client ||= order&.client
    @payment = Payment.new(client: client, order: order, paid_on: Date.current,
                           amount: order&.outstanding.presence || (client&.balance&.positive? ? client.balance : nil))
  end

  def create
    @payment = Payment.new(payment_params)
    if @payment.save
      redirect_to @payment.client, notice: "Cobro registrado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @payment.update(payment_params)
      redirect_to @payment.client, notice: "Cobro actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @payment.destroy
    redirect_to @payment.client, notice: "Cobro eliminado.", status: :see_other
  end

  private
    def set_payment
      @payment = Payment.find(params[:id])
    end

    def payment_params
      params.require(:payment).permit(:client_id, :order_id, :amount, :payment_method, :paid_on, :notes)
    end
end
