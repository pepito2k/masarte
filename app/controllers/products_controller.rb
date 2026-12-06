class ProductsController < ApplicationController
  before_action :set_product, only: %i[edit update destroy]

  def index
    @show_inactive = params[:inactivos].present?
    scope = Product.ordered
    scope = scope.active unless @show_inactive
    @products = scope.group_by { |p| p.category.presence || "Sin categoría" }
  end

  def price_list
    @products = Product.active.ordered
    render layout: "print"
  end

  def new
    @product = Product.new(category: params[:categoria])
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to products_path, notice: "Producto creado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to products_path, notice: "Producto actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @product.destroy
      redirect_to products_path, notice: "Producto eliminado.", status: :see_other
    else
      redirect_to edit_product_path(@product), alert: "El producto ya está en pedidos. Podés desactivarlo en lugar de eliminarlo.", status: :see_other
    end
  end

  private
    def set_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.require(:product).permit(:name, :category, :unit, :price, :active, :position)
    end
end
