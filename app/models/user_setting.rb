# Only presentation preferences can override organization defaults.
class UserSetting < ApplicationRecord
  include PortalContext

  belongs_to :preferred_company, class_name: 'Company', optional: true
  belongs_to :preferred_branch, class_name: 'Branch', optional: true
  enum :preferred_portal, Access::Directory::PORTALS, prefix: true, validate: { allow_nil: true }
  validate :check_context, if: :changing_context?

  def login_preference
    clear_context unless authorized_context?
    access_context
  end

  def access_context
    Access::Context.new(preferred_portal, preferred_company_id, preferred_branch_id)
  end

  def changing_context?
    will_save_change_to_preferred_portal? || will_save_change_to_preferred_company_id? ||
      will_save_change_to_preferred_branch_id?
  end

  def clear_context
    update!(preferred_portal: nil, preferred_company_id: nil, preferred_branch_id: nil)
  end

  include PersonalRecord

  REGIONAL = %i[language_id time_zone_id date_format time_format first_day_of_week].freeze
  belongs_to :language, optional: true
  belongs_to :time_zone, optional: true
  enum :theme, { system: 0, light: 1, dark: 2 }, prefix: true, validate: true
  enum :density, { comfortable: 0, compact: 1, spacious: 2 }, prefix: true, validate: true
  enum :font_size, { small: 0, medium: 1, large: 2, extra_large: 3 }, prefix: true, validate: true
  validates :first_day_of_week, inclusion: { in: 1..7 }, allow_nil: true
  validates :time_format, inclusion: { in: [0, 1] }, allow_nil: true
  validates :date_format, inclusion: { in: %w[dd/mm/yyyy mm/dd/yyyy yyyy-mm-dd] }, length: { maximum: 30 },
                          allow_nil: true
  validates :records_per_page, inclusion: { in: [10, 25, 50, 100] }

  def regional(key, branch: nil, fallback: nil)
    raise ArgumentError unless REGIONAL.include?(key)

    self[key] || self.class.branch_value(key, branch) || fallback
  end

  def self.branch_value(key, branch)
    key == :time_zone_id ? branch&.time_zone_id : branch&.settings&.fetch(key)
  end
end
