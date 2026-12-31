module Authorization
  # Keep permission changes, actor attribution and optimistic version checks atomic.
  class RoleEditor
    def initialize(session, version)
      @session = session
      @version = version
      @context = Context.new(session)
    end

    def create(attributes)
      change('company_roles.create') do
        fields = attributes.slice(:name, :description, :code, :scope_type)
        @session.current_company.roles.create!(**fields, created_by: @session.user)
      end
    end

    def update(role, **options)
      change('company_roles.update') do
        role.lock!
        authorize_edit(role, options.fetch(:version))
        synchronize(role.role_permissions, options.fetch(:keys).compact_blank.uniq)
        role.update!(status: options.fetch(:status), updated_by: @session.user, updated_at: Time.current)
      end
    end

    private

    def change(key, &block)
      @session.with_lock do
        unless @session.context_version == @version && @session.recent? && @context.allowed?(key)
          raise Pundit::NotAuthorizedError
        end

        Audited::Audit.as_user(@session.user, &block)
      end
    end

    def authorize_edit(role, version)
      raise ActiveRecord::StaleObjectError.new(role, 'update') unless role.lock_version.to_s == version.to_s

      own = @context.roles.include?(role)
      raise Pundit::NotAuthorizedError if role.system_role? || role.company_id != @session.current_company_id || own
    end

    def synchronize(existing, keys)
      previous = existing.pluck(:permission_key)
      apply(existing, keys - previous, previous - keys)
    end

    def apply(existing, additions, removals)
      raise Pundit::NotAuthorizedError unless additions.all? { |key| Catalog.delegable?(key) && @context.allowed?(key) }

      existing.where(permission_key: removals).find_each(&:destroy!)
      additions.each { |key| existing.create!(permission_key: key, granted_by: @session.user) }
    end
  end
end
