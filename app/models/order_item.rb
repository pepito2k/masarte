class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :quantity, numericality: { greater_than: 0 }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }

  before_validation :set_prices

  private
    def set_prices
      self.unit_price = product&.price if unit_price.blank? || (new_record? && unit_price.zero?)
      self.subtotal = (quantity || 0) * (unit_price || 0)
    end
end
