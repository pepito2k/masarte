# Ajustes simples de la app guardados como clave/valor.
class Setting < ApplicationRecord
  DEFAULTS = {
    "order_phones" => "094 439384\n096 303327"
  }.freeze

  validates :key, presence: true, uniqueness: true

  def self.[](key)
    record = find_by(key: key.to_s)
    record ? record.value.to_s : DEFAULTS.fetch(key.to_s, "")
  end

  def self.[]=(key, value)
    find_or_initialize_by(key: key.to_s).update!(value: value.to_s.strip)
  end

  def self.order_phones
    self[:order_phones].split(/[\n,;]+/).map(&:strip).compact_blank
  end
end
