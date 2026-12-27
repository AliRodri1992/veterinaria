# Check the type before Rails tries to resolve any polymorphic constant.
module OwnedRecord
  extend ActiveSupport::Concern
  include OrganizationRecord
  include SoftDeletable

  class_methods do
    def owned_by(key, types:)
      belongs_to key, polymorphic: true
      attr_readonly "#{key}_type", "#{key}_id"
      validates "#{key}_type", inclusion: { in: types }, length: { maximum: 100 }
      guard_owner(key, types)
    end

    private

    def guard_owner(key, types)
      validate { validate_owner(key) }
      define_method(key) { super() if types.include?(self["#{key}_type"]) }
    end
  end

  private

  def validate_owner(key)
    owner = public_send(key)
    errors.add(key, :invalid) unless owner && !owner.deleted? && owner.company == company
  end
end
