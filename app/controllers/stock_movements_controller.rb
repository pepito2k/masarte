class StockMovementsController < ApplicationController
  before_action :set_product

  def index
    redirect_to @product
  end

  def new
    @kind = params[:tipo].presence_in(%w[entrada ajuste]) || "entrada"
  end

  def create
    @kind = params[:tipo].presence_in(%w[entrada ajuste]) || "entrada"
    raw = params[:cantidad].to_s.tr(",", ".")
    quantity = raw.match?(/\A\s*-?\d+(\.\d+)?\s*\z/) ? raw.to_d : nil

    if quantity.nil? || (@kind == "entrada" && quantity <= 0) || (@kind == "ajuste" && quantity.negative?)
      @error = @kind == "entrada" ? "Ingresá una cantidad mayor a cero." : "Ingresá la cantidad contada (cero o más)."
      return render :new, status: :unprocessable_entity
    end

    if @kind == "entrada"
      @product.move_stock!(quantity, kind: "entrada", notes: params[:notas].presence || "Ingreso")
      notice = "Se sumaron #{helpers.qty(quantity)} al stock."
    else
      before = @product.stock_quantity
      @product.count_stock!(quantity, notes: params[:notas])
      diff = quantity - before
      notice = diff.zero? ? "El conteo coincide con el stock." : "Stock ajustado a #{helpers.qty(quantity)}."
    end
    redirect_to @product, notice: notice
  end

  private
    def set_product
      @product = Product.find(params[:product_id])
    end
end
