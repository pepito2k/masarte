class QuoteItem < ApplicationRecord
  belongs_to :quote
  belongs_to :product

  validates :quantity, :bonus_quantity, :unit_price, numericality: { greater_than_or_equal_to: 0 }

  before_validation :set_prices

  def special_price?
    unit_price.to_d < list_price.to_d
  end

  def bonus?
    bonus_quantity.to_d.positive?
  end

  # Lo que costarían todas las unidades (cobradas y bonificadas) a precio de lista.
  def list_value
    (quantity.to_d + bonus_quantity.to_d) * list_price.to_d
  end

  private
    def set_prices
      self.list_price = product&.price if list_price.to_d.zero?
      self.unit_price = list_price if unit_price.nil?
      self.bonus_quantity = 0 if bonus_quantity.nil?
      self.subtotal = quantity.to_d * unit_price.to_d
    end
end
