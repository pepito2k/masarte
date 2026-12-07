class ProductsController < ApplicationController
  before_action :set_product, only: %i[show edit update destroy]

  def index
    @filter = params[:filtro].presence_in(%w[activos bajo todos]) || "activos"
    scope = Product.ordered
    scope = scope.active if @filter == "activos"
    scope = scope.low_stock if @filter == "bajo"
    @reserved = Product.reserved_quantities
    @products = scope.group_by { |p| p.category.presence || "Sin categoría" }
  end

  def show
    @reserved = @product.reserved_quantity
    @movements = @product.stock_movements.recent.includes(:order, :user).limit(40)
  end

  def price_list
    @products = Product.active.ordered
    @phones = Setting.order_phones
    render layout: "print"
  end

  def new
    @product = Product.new(category: params[:categoria])
  end

  def create
    @product = Product.new(product_params)
    initial = params.dig(:product, :initial_stock).to_d
    saved = Product.transaction do
      @product.save && (initial.zero? || @product.move_stock!(initial, kind: "entrada", notes: "Stock inicial"))
    end
    if saved
      redirect_to @product, notice: "Producto creado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to @product, notice: "Producto actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @product.destroy
      redirect_to products_path, notice: "Producto eliminado.", status: :see_other
    else
      redirect_to edit_product_path(@product), alert: "El producto ya tiene pedidos o movimientos de stock. Podés desactivarlo en lugar de eliminarlo.", status: :see_other
    end
  end

  private
    def set_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.require(:product).permit(:name, :category, :unit, :price, :min_stock, :active, :position)
    end
end
