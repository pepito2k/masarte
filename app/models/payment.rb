class Payment < ApplicationRecord
  METHODS = {
    "efectivo" => "Efectivo",
    "transferencia" => "Transferencia",
    "cheque" => "Cheque",
    "otro" => "Otro"
  }.freeze

  belongs_to :client
  belongs_to :order, optional: true

  validates :amount, numericality: { greater_than: 0 }
  validates :paid_on, presence: true
  validates :payment_method, inclusion: { in: METHODS.keys }
  validate :order_matches_client

  scope :recent, -> { order(paid_on: :desc, id: :desc) }

  def method_label
    METHODS.fetch(payment_method, payment_method)
  end

  private
    def order_matches_client
      errors.add(:order, "no es de este cliente") if order && order.client_id != client_id
    end
end
