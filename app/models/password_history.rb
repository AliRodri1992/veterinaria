# Old verifiers are internal, immutable and bounded per account.
class PasswordHistory < ApplicationRecord
  belongs_to :user
  enum :change_reason, { user_change: 0, password_reset: 1, security_incident: 2, forced_reset: 3 }, validate: true
  validates :password_digest, presence: true, length: { maximum: 255 }
  scope :newest, -> { order(created_at: :desc, id: :desc) }

  def readonly?
    persisted?
  end

  def matches?(candidate)
    BCrypt::Password.new(password_digest).is_password?(candidate)
  end
end
