module Authorization
  # Resolve access against one live session, never against a supplied tenant ID.
  class Context
    def initialize(session)
      @session = session
    end

    def allowed?(key)
      scope = Catalog.scope(key)
      return false unless scope && live?

      target = membership(scope)
      return false unless target

      Context.decision?(target, key)
    end

    def roles
      return [] unless live?

      Role.scope_types.keys.filter_map { |scope| membership(scope) }.flat_map { |target| Context.roles_for(target) }
    end

    def permissions
      Catalog.entries.keys.select { |key| allowed?(key) }
    end

    def membership(scope)
      case [@session.current_portal, scope.to_s]
      when %w[admin platform] then PlatformMembership.active.find_by(user_id: @session.user_id)
      when %w[app company] then assignment&.company_membership
      when %w[app branch] then assignment
      end
    end

    def self.roles_for(target)
      ids = target.assignments.live.select(:role_id)
      active = Role.active
      roles = active.where(id: ids)
      return roles unless target.is_a?(CompanyMembership) && target.owner?

      roles.or(active.company.where(code: 'company_owner', system_role: true))
    end

    def self.decision?(target, key)
      exception = target.permission_overrides.effective.find_by(permission_key: key)
      return exception.allow? && Catalog.delegable?(key) if exception

      RolePermission.exists?(role_id: Context.roles_for(target).select(:id), permission_key: key)
    end

    private

    def assignment
      @session.directory.assignments.find_by(branch_id: @session.current_branch_id)
    end

    def live?
      @session.reload.state == :active && @session.authorized_context?
    end
  end
end
