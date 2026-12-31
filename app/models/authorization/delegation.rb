module Authorization
  # Resolve the recipient from the active tenant. A supplied membership is never authoritative.
  class Delegation
    def initialize(session)
      @session = session
      @context = Context.new(session)
    end

    def assign(target, role, **period)
      change(target, 'assign') do |recipient|
        authorize_role(role)
        recipient.assignments.create!(role:, status: :active, granted_by: @session.user,
                                      **Delegation.location(recipient), **period.slice(:starts_at, :ends_at))
      end
    end

    def revoke(grant, reason:)
      change(grant.membership, 'revoke') do
        grant.revoke!(actor: @session.user, reason:)
      end
    end

    def override(target, key:, **period)
      change(target, 'assign') do |recipient|
        raise Pundit::NotAuthorizedError unless Catalog.delegable?(key) && @context.allowed?(key)

        recipient.permission_overrides.create!(permission_key: key, granted_by: @session.user,
                                               **Delegation.location(recipient),
                                               **period.slice(:starts_at, :ends_at, :effect, :reason))
      end
    end

    def self.location(recipient)
      recipient.attributes.symbolize_keys.slice(:company_id, :branch_id)
    end

    private

    def authorize_role(role)
      return if @session.current_portal == 'admin' && @session.user.super_admin?
      return if !role.platform? && !role.protected_role? && role.keys.all? { |key| @context.allowed?(key) }

      raise Pundit::NotAuthorizedError
    end

    def change(target, action)
      @session.with_lock do
        authorize_target(target, action)
        recipient = verified_target(target)
        Audited::Audit.as_user(@session.user) { yield recipient }
      end
    end

    def verified_target(target)
      recipient = recipients.fetch(target.class).lock.find(target.id)
      raise Pundit::NotAuthorizedError if recipient.user_id == @session.user_id

      recipient
    end

    def authorize_target(target, action)
      platform = target.is_a?(PlatformMembership)
      key = platform ? "platform_roles.#{action}" : "company_roles.#{action}"
      raise Pundit::NotAuthorizedError unless @session.recent? && @context.allowed?(key)
    end

    def recipients
      { PlatformMembership => PlatformMembership.active,
        CompanyMembership => CompanyMembership.effective.where(company_id: @session.current_company_id),
        BranchMembership => BranchMembership.effective.where(branch_id: @session.current_branch_id) }
    end
  end
end
