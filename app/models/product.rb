class Product < ApplicationRecord
  UNITS = {
    "unidad" => "Unidad",
    "docena" => "Docena",
    "kg" => "Kilo",
    "paquete" => "Paquete",
    "bandeja" => "Bandeja"
  }.freeze

  has_many :order_items, dependent: :restrict_with_error

  normalizes :name, :category, with: ->(v) { v.strip.presence }

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :unit, inclusion: { in: UNITS.keys }

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:category, :position, :name) }

  def unit_label
    UNITS.fetch(unit, unit)
  end

  def self.categories
    where.not(category: nil).distinct.order(:category).pluck(:category)
  end
end
