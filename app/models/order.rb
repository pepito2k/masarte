class Order < ApplicationRecord
  STATUSES = {
    "pendiente" => "Pendiente",
    "entregado" => "Entregado",
    "cancelado" => "Cancelado"
  }.freeze

  DISCOUNT_KINDS = { "porcentaje" => "%", "monto" => "$" }.freeze

  belongs_to :client
  has_many :items, class_name: "OrderItem", dependent: :destroy, inverse_of: :order
  has_many :payments, dependent: :nullify
  has_many :stock_movements, dependent: :nullify

  accepts_nested_attributes_for :items, allow_destroy: true,
    reject_if: ->(attrs) { attrs["quantity"].to_d <= 0 && attrs["id"].blank? }

  validates :delivery_date, presence: true
  validates :status, inclusion: { in: STATUSES.keys }
  validates :discount_kind, inclusion: { in: DISCOUNT_KINDS.keys }
  validates :discount_value, numericality: { greater_than_or_equal_to: 0 }
  validates :discount_value, numericality: { less_than_or_equal_to: 100, message: "no puede ser más de 100%" }, if: -> { discount_kind == "porcentaje" }
  validate :discount_not_above_subtotal
  validate :has_items

  before_validation :drop_empty_items
  before_validation :default_discount
  before_save :compute_total
  after_save :sync_stock!
  before_destroy -> { sync_stock!(force_zero: true) }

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
  def discount?
    discount_amount.to_d.positive?
  end

  def discount_label
    discount_kind == "porcentaje" ? "Descuento #{discount_value.to_d.to_s('F').delete_suffix('.0')}%" : "Descuento"
  end

  def deliver!
    update!(status: "entregado", delivered_at: Time.current, delivery_date: Date.current)
  end

  def paid_amount
    payments.sum(:amount)
  end

  def outstanding
    [ total - paid_amount, 0 ].max
  end

  def paid?
    entregado? && outstanding.zero?
  end

  # El stock se descuenta cuando el pedido se entrega. Esto deja los
  # movimientos del pedido iguales a lo entregado: si se edita, se
  # vuelve a pendiente o se cancela, se registra la diferencia.
  def sync_stock!(force_zero: false)
    delivered = entregado? && !force_zero
    target = Hash.new(0.to_d)
    if delivered
      items.reject(&:marked_for_destruction?).each { |i| target[i.product_id] -= i.quantity.to_d }
    end
    current = stock_movements.group(:product_id).sum(:quantity)
    (target.keys | current.keys).each do |product_id|
      diff = target[product_id] - current.fetch(product_id, 0).to_d
      next if diff.zero?
      Product.find(product_id).move_stock!(diff, kind: (diff.negative? ? "salida" : "devolucion"), order: self,
                                          notes: "Pedido ##{number} · #{client.name}")
    end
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

    def items_subtotal
      items.reject(&:marked_for_destruction?).sum { |i| i.quantity.to_d * i.unit_price.to_d }
    end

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
        errors.add(:discount_value, "no puede ser mayor que el subtotal del pedido")
      end
    end

    def compute_total
      self.subtotal = items_subtotal
      self.discount_amount = computed_discount(subtotal)
      self.total = subtotal - discount_amount
    end
end
