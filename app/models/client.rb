class Client < ApplicationRecord
  has_many :orders, dependent: :restrict_with_error
  has_many :payments, dependent: :restrict_with_error

  normalizes :name, :contact_name, :zone, with: ->(v) { v.strip.presence }
  normalizes :email, with: ->(v) { v.strip.downcase.presence }

  validates :name, presence: true
  validates :latitude, numericality: { in: -90..90 }, allow_nil: true
  validates :longitude, numericality: { in: -180..180 }, allow_nil: true
  validate :coordinates_together

  before_save -> { self.located_at = (located? ? Time.current : nil) }, if: -> { will_save_change_to_latitude? || will_save_change_to_longitude? }

  scope :active, -> { where(active: true) }
  scope :alphabetical, -> { order(Arel.sql("LOWER(clients.name)")) }
  scope :search, ->(q) {
    q.present? ? where("clients.name ILIKE :q OR clients.contact_name ILIKE :q OR clients.zone ILIKE :q", q: "%#{sanitize_sql_like(q)}%") : all
  }

  # Saldo de cuenta corriente: lo entregado menos lo cobrado. Positivo = nos debe.
  def balance
    orders.delivered.sum(:total) - payments.sum(:amount)
  end

  def self.balances
    delivered = Order.delivered.group(:client_id).sum(:total)
    paid = Payment.group(:client_id).sum(:amount)
    (delivered.keys | paid.keys).index_with { |id| delivered.fetch(id, 0) - paid.fetch(id, 0) }
  end

  def whatsapp_number
    return if phone.blank?
    digits = phone.gsub(/\D/, "")
    digits = digits.sub(/\A0/, "")
    digits.start_with?("598") ? digits : "598#{digits}"
  end


  def located?
    latitude.present? && longitude.present?
  end

  def map_url
    if located?
      "https://www.google.com/maps/search/?api=1&query=#{latitude},#{longitude}"
    elsif address.present?
      "https://www.google.com/maps/search/?api=1&query=#{ERB::Util.url_encode([address, zone, "Uruguay"].compact_blank.join(", "))}"
    end
  end

  def directions_url
    "https://www.google.com/maps/dir/?api=1&destination=#{latitude},#{longitude}" if located?
  end

  def initials
    name.split.first(2).map { |w| w[0] }.join.upcase
  end

  private
    def coordinates_together
      errors.add(:base, "La ubicación tiene que tener latitud y longitud") if latitude.present? ^ longitude.present?
    end
end
