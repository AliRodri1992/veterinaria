# Global templates and tenant-owned roles share a namespace per scope.
class Role < ApplicationRecord
  include PublicRecord
  include SoftDeletable

  audited

  belongs_to :company, optional: true
  belongs_to :created_by, class_name: 'User', optional: true
  belongs_to :updated_by, class_name: 'User', optional: true
  has_many :role_permissions, dependent: :destroy
  has_many :platform_membership_roles, dependent: :restrict_with_error
  has_many :company_membership_roles, dependent: :restrict_with_error
  has_many :branch_membership_roles, dependent: :restrict_with_error
  enum :scope_type, { platform: 0, company: 1, branch: 2 }, validate: true
  enum :status, { inactive: 0, active: 1 }, validate: true
  attr_readonly :company_id, :code, :scope_type, :system_role, :protected_role

  normalizes :code, with: ->(value) { value.strip.downcase }
  validates :code, presence: true, format: { with: /\A[a-z][a-z0-9]*(_[a-z0-9]+)*\z/ },
                   uniqueness: { scope: %i[company_id scope_type] }, length: { maximum: 80 }
  validates :position, :lock_version, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :name, length: { maximum: 100 }, allow_nil: true
  validates :description, length: { maximum: 500 }, allow_nil: true
  validates :name, :company, presence: true, unless: :system_role?
  validates :code, exclusion: { in: Authorization::Templates::RESERVED }, unless: :system_role?
  validate :template_identity
  before_destroy :protect_template, prepend: true
  before_restore :reset_activation, prepend: true
  after_restore :save!

  def system_code
    code.to_sym if system_role?
  end

  def keys
    role_permissions.pluck(:permission_key)
  end

  private

  def template_identity
    errors.add(:company, :invalid) if system_role? && company_id
    errors.add(:scope_type, :invalid) if platform? && !system_role?
    check_protection
  end

  def check_protection
    errors.add(:code, :invalid) unless known_template?
    errors.add(:status, :invalid) if protected_role? && !active?
    errors.add(:protected_role, :invalid) unless protected_role? == Authorization::Templates::PROTECTED.include?(code)
  end

  def known_template?
    !system_role? || Authorization::Templates::CODES.fetch(scope_type, []).include?(code)
  end

  def protect_template
    throw :abort if system_role?
  end

  def reset_activation
    self.status = :inactive
  end
end
