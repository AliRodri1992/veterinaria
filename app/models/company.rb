# Tenant root. Activate after onboarding the first operational branch.
class Company < ApplicationRecord
  has_many :roles, dependent: nil
  has_many :company_memberships, dependent: nil
  has_many :users, through: :company_memberships
  has_many :branch_memberships, dependent: nil
  validate :operational_owner, if: :active?
  before_validation :ensure_settings, on: :create
  before_save :stamp_transition, if: :will_save_change_to_status?
  after_update -> { Access::Invalidator.company(id) }, if: :saved_change_to_status?
  after_destroy -> { Access::Invalidator.company(id) }

  def operational_owner
    errors.add(:company_memberships, :blank) unless company_memberships.owners.exists?
  end

  has_many :business_hours, dependent: :restrict_with_error
  has_many :special_closures, dependent: :restrict_with_error
  has_many :branch_settings, dependent: :restrict_with_error

  include Establishment

  has_many :branches, dependent: :restrict_with_error
  has_one :company_setting, inverse_of: :company, autosave: true, dependent: :restrict_with_error

  attr_readonly :code
  normalizes :tax_identifier, with: ->(id) { id.strip.upcase.presence }
  validates :code, length: { maximum: 30 }, allow_nil: true
  validates :name, length: { maximum: 150 }, allow_nil: true
  validates :website, length: { maximum: 500 }, allow_nil: true
  validates :legal_name, length: { maximum: 255 }, allow_nil: true
  validates :tax_identifier, length: { maximum: 50 }, allow_nil: true
  validates :code, uniqueness: true
  validates :email, presence: true
  validates :tax_identifier, uniqueness: { scope: :country_id, conditions: -> { kept } }, allow_nil: true
  validates :legal_name, :tax_identifier, presence: true, on: :billing
  validate :operational_branch, if: :active?

  def company
    self
  end

  private

  def ensure_settings
    build_company_setting if country && !company_setting
  end

  def operational_branch
    errors.add(:branches, :blank) unless branches.active.exists?
  end

  def stamp_transition
    now = Time.current
    self.activated_at ||= now if active?
    self.suspended_at = now if suspended?
  end
end
