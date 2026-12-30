# Check the type before Rails tries to resolve any polymorphic constant.
module OwnedRecord
  extend ActiveSupport::Concern
  include PublicRecord
  include SoftDeletable

  class_methods do
    def owned_by(key, types:)
      owner_scope(types)
      belongs_to key, polymorphic: true
      attr_readonly "#{key}_type", "#{key}_id"
      validates "#{key}_type", inclusion: { in: types }, length: { maximum: 100 }
      guard_owner(key, types)
    end

    private

    def owner_scope(types)
      if types.include?('UserProfile')
        belongs_to :company, optional: true
        attr_readonly :company_id
      else
        include OrganizationRecord
      end
    end

    def guard_owner(key, types)
      validate { validate_owner(key) }
      define_method(key) { super() if types.include?(self["#{key}_type"]) }
    end
  end

  private

  def validate_owner(key)
    owner = public_send(key)
    valid = owner.is_a?(UserProfile) ? personal_owner?(owner) : institutional_owner?(owner)
    errors.add(key, :invalid) unless valid
  end

  def personal_owner?(owner)
    company_id.blank? && company.blank? && owner.user&.kept?
  end

  def institutional_owner?(owner)
    company.present? && !company.deleted? && owner&.company == company && !owner.deleted?
  end
end
