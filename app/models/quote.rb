class Quote < ApplicationRecord
  STATUSES = {
    "abierto" => "Abierto",
    "aceptado" => "Aceptado",
    "rechazado" => "Rechazado",
    "convertido" => "Pedido"
  }.freeze
  VALID_DAYS = 15

  include Discountable

  belongs_to :client, optional: true
  belongs_to :order, optional: true
  has_many :items, class_name: "QuoteItem", dependent: :destroy, inverse_of: :quote
  has_secure_token :token

  accepts_nested_attributes_for :items, allow_destroy: true,
    reject_if: ->(attrs) { attrs["quantity"].to_d <= 0 && attrs["bonus_quantity"].to_d <= 0 && attrs["id"].blank? }

  normalizes :prospect_name, :prospect_phone, with: ->(v) { v.strip.presence }

  validates :issued_on, presence: true
  validates :status, inclusion: { in: STATUSES.keys }
  validate :client_or_prospect
  validate :has_items
  validate { errors.add(:valid_until, "no puede ser antes de la fecha del presupuesto") if valid_until && issued_on && valid_until < issued_on }

  before_validation :drop_empty_items

  scope :recent, -> { order(issued_on: :desc, id: :desc) }
  scope :open, -> { where(status: %w[abierto aceptado]) }

  def number
    id.to_s.rjust(4, "0")
  end

  def status_label
    expired? ? "Vencido" : STATUSES.fetch(status, status)
  end

  def status_key
    expired? ? "vencido" : status
  end

  STATUSES.each_key do |s|
    define_method("#{s}?") { status == s }
  end

  def expired?
    abierto? && valid_until.present? && valid_until < Date.current
  end

  def recipient_name
    client&.name || prospect_name
  end

  def recipient_phone
    client&.phone.presence || prospect_phone
  end

  def whatsapp_number
    Client.whatsapp_digits(recipient_phone)
  end

  def benefit_list
    benefits.to_s.lines.map(&:strip).reject(&:blank?)
  end

  # Lo que el cliente se ahorra frente a la lista de precios: precio especial, bonificaciones y descuento.
  def savings
    items.sum { |i| i.list_value - i.subtotal.to_d } + discount_amount.to_d
  end

  def convertible?
    !convertido? && !rechazado?
  end

  # Crea el pedido con los mismos productos, precios, bonificaciones y descuento.
  def convert_to_order!(delivery_date:, client: self.client)
    transaction do
      order = Order.new(client: client, delivery_date: delivery_date, discount_kind: discount_kind,
                        discount_value: discount_value, notes: order_notes)
      items.each do |item|
        order.items.build(product: item.product, quantity: item.quantity, bonus_quantity: item.bonus_quantity,
                          unit_price: item.unit_price)
      end
      order.save!
      update!(order: order, status: "convertido", client: client)
      order
    end
  end

  private
    def order_notes
      [ "Presupuesto ##{number}", *benefit_list, notes.presence ].compact.join("\n")
    end

    def client_or_prospect
      errors.add(:base, "Elegí un cliente o escribí a quién va dirigido") if client.nil? && prospect_name.blank?
    end

    def has_items
      errors.add(:base, "Agregá al menos un producto al presupuesto") if items.reject(&:marked_for_destruction?).none?
    end

    def drop_empty_items
      items.each { |i| i.mark_for_destruction if i.quantity.to_d <= 0 && i.bonus_quantity.to_d <= 0 }
    end

    def items_subtotal
      items.reject(&:marked_for_destruction?).sum { |i| i.quantity.to_d * i.unit_price.to_d }
    end
end
