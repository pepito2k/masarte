class User < ApplicationRecord
  ROLES = { "editor" => "Puede editar", "lector" => "Solo lectura" }.freeze

  has_secure_password
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true
  validates :role, inclusion: { in: ROLES.keys }
  validates :password, length: { minimum: 8 }, allow_nil: true

  def read_only?
    role == "lector"
  end

  def role_label
    ROLES.fetch(role, role)
  end

  def display_name
    name.presence || email_address.split("@").first
  end
end
