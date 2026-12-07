class OrdersController < ApplicationController
  before_action :set_order, only: %i[show edit update destroy deliver cancel reopen]

  def index
    @view = params[:ver].presence || "dia"
    @date = parse_date(params[:fecha])
    scope = Order.includes(:client)
    @orders =
      case @view
      when "pendientes" then scope.pending.order(:delivery_date, :id)
      when "todos" then scope.recent.limit(100)
      else scope.for_day(@date).order(:status, :id)
      end
  end

  def show
    @items = @order.items.includes(:product).sort_by { |i| [ i.product.category.to_s, i.product.position, i.product.name ] }
  end

  def new
    client = Client.find_by(id: params[:cliente])
    @order = Order.new(client: client, delivery_date: parse_date(params[:fecha], Date.tomorrow))
    build_items
  end

  def create
    @order = Order.new(order_params)
    if @order.save
      redirect_to @order, notice: "Pedido ##{@order.number} creado."
    else
      build_items
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    build_items
  end

  def update
    if @order.update(order_params)
      redirect_to @order, notice: "Pedido actualizado."
    else
      build_items
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @order.destroy
    redirect_to orders_path, notice: "Pedido eliminado.", status: :see_other
  end

  def deliver
    @order.deliver!
    if params[:cobrar].present?
      @order.payments.create!(client: @order.client, amount: @order.outstanding, paid_on: Date.current,
                              payment_method: params[:metodo].presence_in(Payment::METHODS.keys) || "efectivo")
      redirect_back_or_to @order, notice: "Pedido entregado y cobrado."
    else
      redirect_back_or_to @order, notice: "Pedido marcado como entregado."
    end
  end

  def cancel
    @order.update!(status: "cancelado")
    redirect_to @order, notice: "Pedido cancelado."
  end

  def reopen
    @order.update!(status: "pendiente", delivered_at: nil)
    redirect_to @order, notice: "El pedido volvió a pendiente."
  end

  private
    def set_order
      @order = Order.find(params[:id])
    end

    def order_params
      params.require(:order).permit(:client_id, :delivery_date, :notes, :discount_kind, :discount_value,
                                    items_attributes: %i[id product_id quantity])
    end

    # Una línea por cada producto activo (más los que ya estén en el pedido),
    # para cargar cantidades rápido desde el celular.
    def build_items
      existing = @order.items.index_by(&:product_id)
      products = Product.active.ordered.to_a
      products |= existing.values.map(&:product)
      @lines = products.map do |product|
        existing[product.id] || @order.items.build(product: product, quantity: 0, unit_price: product.price)
      end
      @lines.sort_by! { |i| [ i.product.category.to_s, i.product.position, i.product.name ] }
      @reserved = Product.reserved_quantities
    end
end
