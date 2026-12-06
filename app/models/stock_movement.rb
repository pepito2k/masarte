class StockMovement < ApplicationRecord
  KINDS = {
    "entrada" => "Ingreso",
    "salida" => "Entrega",
    "devolucion" => "Devolución",
    "ajuste" => "Ajuste"
  }.freeze

  belongs_to :product
  belongs_to :order, optional: true
  belongs_to :user, optional: true

  validates :kind, inclusion: { in: KINDS.keys }
  validates :quantity, numericality: { other_than: 0 }

  scope :recent, -> { order(created_at: :desc, id: :desc) }

  def kind_label
    KINDS.fetch(kind, kind)
  end
end
