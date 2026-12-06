class ClientsController < ApplicationController
  before_action :set_client, only: %i[show edit update destroy]

  def index
    @filter = params[:filtro].presence || "activos"
    scope = Client.search(params[:q]).alphabetical
    scope = scope.active if @filter == "activos"
    @balances = Client.balances
    scope = scope.where(id: @balances.select { |_, v| v.positive? }.keys) if @filter == "deudores"
    @clients = scope
  end

  def show
    @balance = @client.balance
    entries = @client.orders.delivered.map { |o| { date: o.delivery_date, kind: :order, record: o, amount: o.total } } +
              @client.payments.map { |p| { date: p.paid_on, kind: :payment, record: p, amount: -p.amount } }
    @statement = entries.sort_by { |e| [e[:date], e[:kind] == :order ? 0 : 1, e[:record].id] }.reverse.first(30)
    @pending_orders = @client.orders.pending.order(:delivery_date)
  end

  def new
    @client = Client.new
  end

  def create
    @client = Client.new(client_params)
    if @client.save
      redirect_to @client, notice: "Cliente creado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @client.update(client_params)
      redirect_to @client, notice: "Cliente actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @client.destroy
      redirect_to clients_path, notice: "Cliente eliminado.", status: :see_other
    else
      redirect_to edit_client_path(@client), alert: "No se puede eliminar un cliente con pedidos o cobros. Podés marcarlo como inactivo.", status: :see_other
    end
  end

  private
    def set_client
      @client = Client.find(params[:id])
    end

    def client_params
      params.require(:client).permit(:name, :contact_name, :phone, :email, :address, :zone, :rut, :notes, :active)
    end
end
