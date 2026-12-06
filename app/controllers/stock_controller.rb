# Carga rápida de stock de todos los productos en una sola pantalla.
class StockController < ApplicationController
  MODES = %w[ingreso conteo].freeze

  def edit
    @mode = params[:modo].presence_in(MODES) || "ingreso"
    @products = Product.active.ordered
  end

  def update
    @mode = params[:modo].presence_in(MODES) || "ingreso"
    notes = params[:notas].presence
    values = params.fetch(:cantidades, {}).to_unsafe_h.filter_map do |id, raw|
      raw = raw.to_s.strip.tr(",", ".")
      next if raw.blank?
      return invalid("“#{raw}” no es una cantidad válida.") unless raw.match?(/\A\d+(\.\d+)?\z/)
      [ id.to_i, raw.to_d ]
    end

    changed = 0
    Product.transaction do
      products = Product.where(id: values.map(&:first)).index_by(&:id)
      values.each do |id, quantity|
        product = products[id] or next
        if @mode == "ingreso"
          next if quantity.zero?
          product.move_stock!(quantity, kind: "entrada", notes: notes || "Carga de stock")
          changed += 1
        else
          next if quantity == product.stock_quantity
          product.count_stock!(quantity, notes: notes || "Conteo general")
          changed += 1
        end
      end
    end

    if changed.zero?
      redirect_to stock_path(modo: @mode), alert: "No cargaste ninguna cantidad nueva."
    else
      redirect_to products_path, notice: "Stock actualizado en #{changed} #{changed == 1 ? 'producto' : 'productos'}."
    end
  end

  private
    def invalid(message)
      redirect_to stock_path(modo: @mode), alert: message
    end
end
