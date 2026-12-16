class QuotesController < ApplicationController
  before_action :set_quote, only: %i[show edit update destroy convert mark]

  def index
    @view = params[:ver].presence_in(%w[abiertos todos]) || "abiertos"
    scope = Quote.includes(:client).recent
    @quotes = @view == "abiertos" ? scope.open : scope.limit(100)
  end

  def show
    @items = sorted(@quote.items.includes(:product))
    @share_url = shared_quote_url(@quote.token)
  end

  def new
    source = Quote.find_by(id: params[:copiar])
    @quote = source ? copy_of(source) : Quote.new(client: Client.find_by(id: params[:cliente]))
    @quote.issued_on = Date.current
    @quote.valid_until = Date.current + Quote::VALID_DAYS
    build_items
  end

  def create
    @quote = Quote.new(quote_params)
    if @quote.save
      redirect_to @quote, notice: "Presupuesto ##{@quote.number} creado."
    else
      build_items
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    if @quote.convertido?
      redirect_to @quote, alert: "Este presupuesto ya es un pedido: editá el pedido."
    else
      build_items
    end
  end

  def update
    if @quote.convertido?
      redirect_to @quote, alert: "Este presupuesto ya es un pedido: editá el pedido.", status: :see_other
    elsif @quote.update(quote_params)
      redirect_to @quote, notice: "Presupuesto actualizado."
    else
      build_items
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @quote.destroy
    redirect_to quotes_path, notice: "Presupuesto eliminado.", status: :see_other
  end

  def mark
    status = params[:status].presence_in(%w[abierto aceptado rechazado])
    if status && !@quote.convertido?
      @quote.update!(status: status)
      redirect_to @quote, notice: "Presupuesto marcado como #{Quote::STATUSES[status].downcase}.", status: :see_other
    else
      redirect_to @quote, status: :see_other
    end
  end

  def convert
    unless @quote.convertible?
      return redirect_to(@quote, alert: "Este presupuesto no se puede pasar a pedido.", status: :see_other)
    end

    client = @quote.client || conversion_client
    if client.nil?
      redirect_to @quote, alert: "Elegí el cliente del pedido.", status: :see_other
    else
      order = @quote.convert_to_order!(delivery_date: parse_date(params[:delivery_date], Date.tomorrow), client: client)
      redirect_to order, notice: "Pedido ##{order.number} creado desde el presupuesto ##{@quote.number}."
    end
  rescue ActiveRecord::RecordInvalid => e
    redirect_to @quote, alert: "No se pudo crear el pedido: #{e.record.errors.full_messages.to_sentence}", status: :see_other
  end

  private
    def set_quote
      @quote = Quote.find(params[:id])
    end

    def quote_params
      params.require(:quote).permit(:client_id, :prospect_name, :prospect_phone, :issued_on, :valid_until,
                                    :benefits, :notes, :discount_kind, :discount_value,
                                    items_attributes: %i[id product_id quantity bonus_quantity unit_price])
    end

    # Si el presupuesto era para alguien que todavía no es cliente, se elige uno o se da de alta con sus datos.
    def conversion_client
      if params[:client_id] == "nuevo"
        Client.create!(name: @quote.prospect_name, phone: @quote.prospect_phone)
      else
        Client.find_by(id: params[:client_id])
      end
    end

    def copy_of(source)
      Quote.new(client: source.client, prospect_name: source.prospect_name, prospect_phone: source.prospect_phone,
                benefits: source.benefits, notes: source.notes, discount_kind: source.discount_kind,
                discount_value: source.discount_value).tap do |quote|
        source.items.each do |i|
          quote.items.build(product: i.product, quantity: i.quantity, bonus_quantity: i.bonus_quantity,
                            unit_price: i.unit_price, list_price: i.product.price)
        end
      end
    end

    def sorted(items)
      items.sort_by { |i| [ i.product.category.to_s, i.product.position, i.product.name ] }
    end

    # Una línea por producto activo (más los que ya estén en el presupuesto).
    def build_items
      existing = @quote.items.index_by(&:product_id)
      products = Product.active.ordered.to_a | existing.values.map(&:product)
      @lines = sorted(products.map do |product|
        existing[product.id] || @quote.items.build(product: product, quantity: 0, unit_price: product.price, list_price: product.price)
      end)
    end
end
