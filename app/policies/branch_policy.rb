# Opt in per resource by overriding permissions. A role never implies cross-branch access.
class BranchPolicy < ApplicationPolicy
  def self.permissions
    {}
  end

  def index?
    permitted?(:index)
  end

  %i[show create update destroy export download restore].each do |operation|
    define_method(:"#{operation}?") do
      permitted?(operation) && same_branch?
    end
  end

  # Preserve any restrictions already applied to the relation.
  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user.is_a?(BranchAccess) && Pundit.policy!(user, model).index?

      scope.where(company_id: user.company_id, branch_id: user.branch_id)
    end

    private

    def model
      scope.is_a?(Class) ? scope : scope.model
    end
  end

  private

  def permitted?(operation)
    return false unless user.is_a?(BranchAccess)

    Array(user.role).any? { |role| self.class.permissions.fetch(role, []).include?(operation) }
  end

  def same_branch?
    record.company_id == user.company_id && record.branch_id == user.branch_id
  end
end
