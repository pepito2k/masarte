class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :quantity, :bonus_quantity, numericality: { greater_than_or_equal_to: 0 }
  validate { errors.add(:quantity, "tiene que ser mayor que 0") unless units.positive? }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }

  before_validation :set_prices

  # Unidades que salen del stock: las cobradas más las bonificadas.
  def units
    quantity.to_d + bonus_quantity.to_d
  end

  private
    def set_prices
      self.unit_price = product&.price if unit_price.blank? || (new_record? && unit_price.zero?)
      self.subtotal = (quantity || 0) * (unit_price || 0)
    end
end
