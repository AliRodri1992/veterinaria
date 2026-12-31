# A physical or mobile facility in a single company.
class Branch < ApplicationRecord
  has_many :branch_memberships, dependent: nil
  has_many :company_memberships, through: :branch_memberships
  has_many :users, through: :company_memberships
  after_update -> { Access::Invalidator.company(company_id) }, if: :saved_change_to_status?
  after_destroy -> { Access::Invalidator.company(company_id) }

  include OrganizationRecord
  include Establishment

  belongs_to :time_zone
  has_many :business_hours, dependent: :restrict_with_error
  has_many :special_closures, dependent: :restrict_with_error
  has_one :branch_setting, inverse_of: :branch, dependent: :restrict_with_error

  enum :branch_type, { clinic: 0, hospital: 1, consulting_office: 2, laboratory: 3, pharmacy: 4,
                       grooming: 5, mobile_unit: 6, other: 7 },
       validate: true
  validates :code, length: { maximum: 30 }, allow_nil: true
  validates :name, length: { maximum: 150 }, allow_nil: true
  validates :website, length: { maximum: 500 }, allow_nil: true
  validates :code, uniqueness: { scope: :company_id, conditions: -> { kept } }
  validates :company_id, uniqueness: { conditions: -> { kept.active.where(is_headquarters: true) } },
                         if: -> { active? && is_headquarters? }
  validates :closed_on, comparison: { greater_than_or_equal_to: :opened_on }, if: -> { closed_on && opened_on }
  validates :provides_emergency_service, inclusion: { in: [true] }, if: :emergency_24_hours?
  validate :publication_requirements, if: :is_public?
  validate :keep_operating, if: -> { status_in_database == 'active' && !active? }
  before_destroy { throw :abort if active? && last_active_branch? }

  def effective_email
    email || company.email
  end

  def effective_logo
    logo.attached? ? logo : company.logo
  end

  def public_social_profiles
    local_networks = social_profiles.select(:social_network_id)
    inherited = company.social_profiles.published.where.not(social_network_id: local_networks)
    social_profiles.published.or(inherited).order(:position, :id)
  end

  def settings
    SettingsResolver.new(company.company_setting, branch_setting)
  end

  def make_headquarters
    company.with_lock do
      company.branches.active.where(is_headquarters: true).where.not(id: id).find_each do |old|
        old.update!(is_headquarters: false)
      end
      update!(is_headquarters: true, status: :active)
    end
  end

  def reachable_after_change?(phone_id, replacement)
    return true unless is_public? && provides_emergency_service?

    replacement.try(:public_emergency?) || phones.active.emergency.where.not(id: phone_id).exists?(is_public: true)
  end

  private

  def publication_requirements
    errors.add(:addresses, :blank) unless addresses.exists?
    errors.add(:status, :invalid) unless active? && company&.active?
    errors.add(:phones, :blank) if provides_emergency_service? && !public_emergency_phone?
  end

  def public_emergency_phone?
    phones.active.emergency.exists?(is_public: true)
  end

  def keep_operating
    errors.add(:status, :invalid) if last_active_branch?
  end

  def last_active_branch?
    company.lock!.active? && !company.branches.active.where.not(id: id).exists?
  end
end
