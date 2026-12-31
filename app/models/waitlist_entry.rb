# Prelaunch interest is independent of identities and tenant memberships.
class WaitlistEntry < ApplicationRecord
  include PublicRecord

  audited only: %i[status followed_at consented_at notice_version]

  STATES = { 'registered' => 'Registrado', 'contacted' => 'Contactado', 'invited' => 'Invitado',
             'enabled' => 'Acceso habilitado', 'converted' => 'Convertido en cliente',
             'uninterested' => 'Sin interés', 'cancelled' => 'Cancelado' }.freeze
  enum :status, STATES.keys.index_with(&:itself), validate: true
  generates_token_for(:invitation, expires_in: 7.days) { invitation }
  generates_token_for(:preview, expires_in: 30.days) { invitation }

  normalizes :email, with: ->(value) { value.strip.downcase }
  normalizes :clinic, :full_name, with: ->(value) { value.squish }
  normalizes :phone, :plan, with: ->(value) { value.strip.presence }
  validates :email, presence: true, uniqueness: true, length: { maximum: 254 }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :full_name, :clinic, presence: true, length: { maximum: 150 }
  validates :branches, numericality: { only_integer: true, in: 1..9999 }, allow_nil: true
  validates :phone, length: { maximum: 25 }, format: { with: /\A[+()\d .-]{7,25}\z/ }, allow_nil: true
  validates :plan, inclusion: { in: %w[Básico Profesional Empresarial] }, allow_nil: true
  validates :consented_at, :notice_version, presence: true

  def report_row
    [created_at.iso8601, full_name, clinic, email, phone, branches, plan, STATES.fetch(status)]
  end

  def pending_invite?(version)
    invited? && invitation == version
  end

  def redeem
    with_lock do
      next false unless invited? && yield

      update!(status: 'enabled', invitation: SecureRandom.uuid)
    end
  end
end
