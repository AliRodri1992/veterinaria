# An institutional contact does not need login credentials.
class Contact < ApplicationRecord
  include OwnedRecord
  include Reachable

  owned_by :contactable, types: %w[Company Branch]
  enum :contact_type,
       { general: 0, legal_representative: 1, administrative: 2, billing: 3,
         technical: 4, medical_director: 5, emergency: 6,
         commercial: 7, other: 8 }, prefix: true, validate: true
  enum :status, { inactive: 0, active: 1 }, validate: true
  validates :first_name, :middle_name, :last_name, :second_last_name, length: { maximum: 100 }, allow_nil: true
  validates :job_title, :department, length: { maximum: 150 }, allow_nil: true
  validates :first_name, :last_name, presence: true
  validates :contact_type, uniqueness: { scope: %i[company_id contactable_type contactable_id],
                                         conditions: -> { kept.active.where(is_primary: true) } },
                           if: -> { active? && is_primary? }
  validate :contact_channel

  def full_name
    [first_name, middle_name, last_name, second_last_name].compact_blank.join(' ')
  end

  def reachable_after_change?(phone_id, replacement)
    email.present? || replacement.try(:active?) || phones.active.where.not(id: phone_id).exists?
  end

  private

  def contact_channel
    errors.add(:email, :blank) unless email || phones.any?(&:active?)
  end
end
