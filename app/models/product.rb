class Product < ApplicationRecord
  UNITS = {
    "unidad" => "Unidad",
    "docena" => "Docena",
    "kg" => "Kilo",
    "paquete" => "Paquete",
    "bandeja" => "Bandeja"
  }.freeze

  has_many :order_items, dependent: :restrict_with_error
  has_many :stock_movements, dependent: :restrict_with_error

  normalizes :name, :category, with: ->(v) { v.strip.presence }

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :unit, inclusion: { in: UNITS.keys }
  validates :min_stock, numericality: { greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:category, :position, :name) }
  scope :low_stock, -> { active.where("products.stock_quantity <= products.min_stock AND (products.min_stock > 0 OR products.stock_quantity < 0)") }

  # Suma (o resta) stock dejando registrado el movimiento.
  def move_stock!(delta, kind:, order: nil, notes: nil)
    delta = delta.to_d
    return if delta.zero?
    transaction do
      self.class.where(id: id).update_all([ "stock_quantity = stock_quantity + ?", delta ])
      reload
      stock_movements.create!(kind: kind, quantity: delta, order: order, notes: notes,
                              user: Current.user, balance_after: stock_quantity)
    end
  end

  # Fija el stock a lo contado físicamente.
  def count_stock!(counted, notes: nil)
    move_stock!(counted.to_d - stock_quantity, kind: "ajuste", notes: notes.presence || "Conteo")
  end

  # Cantidad comprometida en pedidos pendientes.
  def reserved_quantity
    order_items.joins(:order).merge(Order.pending).sum(:quantity)
  end

  def self.reserved_quantities
    OrderItem.joins(:order).merge(Order.pending).group(:product_id).sum(:quantity)
  end

  def low_stock?
    stock_quantity.negative? || (min_stock.positive? && stock_quantity <= min_stock)
  end

  def stock_status
    if stock_quantity <= 0 then "agotado"
    elsif low_stock? then "bajo"
    else "ok"
    end
  end

  UNIT_SHORT = { "unidad" => "u.", "docena" => "doc.", "kg" => "kg", "paquete" => "paq.", "bandeja" => "band." }.freeze

  def unit_label
    UNITS.fetch(unit, unit)
  end

  def unit_short
    UNIT_SHORT.fetch(unit, unit)
  end

  def self.categories
    where.not(category: nil).distinct.order(:category).pluck(:category)
  end
end
