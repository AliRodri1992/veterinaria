# Global templates are visible inside their own portal and never editable here.
class RolePolicy < ApplicationPolicy
  def index?
    user.allowed?('platform_roles.read') || user.allowed?('company_roles.read')
  end

  def create?
    user.allowed?('company_roles.create')
  end

  def update?
    !record.system_role? && user.allowed?('company_roles.update')
  end

  # Keep the platform catalog separate from tenant templates.
  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.platform if user.allowed?('platform_roles.read')
      return scope.none unless user.allowed?('company_roles.read')

      scope.where(scope_type: %i[company branch], company_id: [nil, user.membership('company').company_id])
    end
  end
end
