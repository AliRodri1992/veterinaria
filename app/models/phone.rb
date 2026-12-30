# Store dialable international numbers independently of local formatting.
class Phone < ApplicationRecord
  include OwnedRecord

  belongs_to :country
  owned_by :phoneable, types: %w[Company Branch Contact UserProfile]
  enum :phone_type, { landline: 0, mobile: 1, office: 2, emergency: 3, fax: 4, other: 5 },
       validate: true
  enum :status, { inactive: 0, active: 1 }, validate: true
  normalizes :extension, with: ->(value) { value.strip.presence }
  before_validation :normalize_phone, if: -> { country && number.present? }
  validates :number, length: { maximum: 16 }, allow_nil: true
  validates :extension, length: { maximum: 15 }, allow_nil: true
  validates :label, length: { maximum: 100 }, allow_nil: true
  validates :extension, format: { with: /\A\d{1,15}\z/ }, allow_nil: true
  validates :number, presence: true, uniqueness: { scope: %i[company_id phoneable_type phoneable_id extension],
                                                   conditions: -> { kept } }
  validates :phoneable_id, uniqueness: { scope: %i[company_id phoneable_type],
                                         conditions: -> { kept.active.where(is_primary: true) } },
                           if: -> { is_primary? && active? && phoneable_id }
  validates :is_public, exclusion: { in: [true] }, if: -> { %w[Contact UserProfile].include?(phoneable_type) }

  validate(on: :update) { channel_preserved?(self) }
  before_destroy { throw :abort unless channel_preserved?(nil) }

  def public_emergency?
    active? && emergency? && is_public?
  end

  private

  def channel_preserved?(replacement)
    return true unless %w[Branch Contact].include?(phoneable_type)
    return true if phoneable.class.lock.find(phoneable_id).reachable_after_change?(id, replacement)

    errors.add(:base, :invalid)
    false
  end

  def normalize_phone
    region = country.code
    parsed = Phonelib.parse(number, region)
    errors.add(:number, :invalid) unless parsed.valid_for_country?(region)
    self.number = parsed.e164
  end
end
