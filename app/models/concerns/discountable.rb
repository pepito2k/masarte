# Descuento sobre el total, en porcentaje o monto fijo. Lo comparten pedidos y presupuestos.
# Quien lo incluye define items_subtotal.
module Discountable
  extend ActiveSupport::Concern

  DISCOUNT_KINDS = { "porcentaje" => "%", "monto" => "$" }.freeze

  included do
    validates :discount_kind, inclusion: { in: DISCOUNT_KINDS.keys }
    validates :discount_value, numericality: { greater_than_or_equal_to: 0 }
    validates :discount_value, numericality: { less_than_or_equal_to: 100, message: "no puede ser más de 100%" }, if: -> { discount_kind == "porcentaje" }
    validate :discount_not_above_subtotal

    before_validation :default_discount
    before_save :compute_total
  end

  def discount?
    discount_amount.to_d.positive?
  end

  def discount_label
    discount_kind == "porcentaje" ? "Descuento #{discount_value.to_d.to_s('F').delete_suffix('.0')}%" : "Descuento"
  end

  private
    def computed_discount(base)
      value = discount_value.to_d
      amount = discount_kind == "porcentaje" ? (base * value / 100).round(2) : value
      amount.clamp(0, base)
    end

    # Un descuento vacío en el formulario llega como "" y significa "sin descuento".
    def default_discount
      self.discount_kind = "porcentaje" if discount_kind.blank?
      self.discount_value = 0 if discount_value_before_type_cast.to_s.strip.empty?
    end

    def discount_not_above_subtotal
      if discount_kind == "monto" && discount_value.to_d > items_subtotal
        errors.add(:discount_value, "no puede ser mayor que el subtotal")
      end
    end

    def compute_total
      self.subtotal = items_subtotal
      self.discount_amount = computed_discount(subtotal)
      self.total = subtotal - discount_amount
    end
end
