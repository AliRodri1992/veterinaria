module Platform
  # Only callable from the operator task. Existing accounts must prove ownership again.
  class BootstrapSuperAdmin
    def self.call(email:, password:)
      Audited::Audit.as_user('platform:bootstrap') do
        Role.transaction do
          role = Authorization::Administrators.template.lock!
          next :already_initialized if PlatformMembershipRole.with_deleted.exists?(role_id: role.id)

          grant(verified_user(email, password), role)
        end
      end
    end

    def self.verified_user(email, password)
      user = User.active.lock.find_by!(email: email.strip.downcase)
      raise Pundit::NotAuthorizedError if user.locked? || !user.valid_password?(password)

      user
    end

    def self.grant(user, role)
      membership = PlatformMembership.create_with(status: :active).find_or_create_by!(user:)
      raise Pundit::NotAuthorizedError unless membership.active?

      membership.platform_membership_roles.create!(role:, status: :active)
      user.revoke_sessions(:administrator)
      :created
    end

    private_class_method :verified_user, :grant
  end
end
