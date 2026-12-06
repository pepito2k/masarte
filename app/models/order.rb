class Order < ApplicationRecord
  STATUSES = {
    "pendiente" => "Pendiente",
    "entregado" => "Entregado",
    "cancelado" => "Cancelado"
  }.freeze

  belongs_to :client
  has_many :items, class_name: "OrderItem", dependent: :destroy, inverse_of: :order
  has_many :payments, dependent: :nullify

  accepts_nested_attributes_for :items, allow_destroy: true,
    reject_if: ->(attrs) { attrs["quantity"].to_d <= 0 && attrs["id"].blank? }

  validates :delivery_date, presence: true
  validates :status, inclusion: { in: STATUSES.keys }
  validate :has_items

  before_validation :drop_empty_items
  before_save :compute_total

  scope :pending, -> { where(status: "pendiente") }
  scope :delivered, -> { where(status: "entregado") }
  scope :not_cancelled, -> { where.not(status: "cancelado") }
  scope :recent, -> { order(delivery_date: :desc, id: :desc) }
  scope :for_day, ->(date) { where(delivery_date: date) }

  def number
    id.to_s.rjust(5, "0")
  end

  def status_label
    STATUSES.fetch(status, status)
  end

  STATUSES.each_key do |s|
    define_method("#{s}?") { status == s }
  end

  # Al entregar, la fecha del pedido pasa a ser el día real de entrega
  # para que la cuenta corriente quede ordenada.
  def deliver!
    update!(status: "entregado", delivered_at: Time.current, delivery_date: Date.current)
  end

  def paid_amount
    payments.sum(:amount)
  end

  def outstanding
    [total - paid_amount, 0].max
  end

  def paid?
    entregado? && outstanding.zero?
  end

  private
    def drop_empty_items
      items.each { |i| i.mark_for_destruction if i.persisted? && i.quantity.to_d <= 0 }
    end

    def has_items
      if items.reject(&:marked_for_destruction?).none?
        errors.add(:base, "Agregá al menos un producto al pedido")
      end
    end

    def compute_total
      self.total = items.reject(&:marked_for_destruction?).sum { |i| i.quantity.to_d * i.unit_price.to_d }
    end
end
