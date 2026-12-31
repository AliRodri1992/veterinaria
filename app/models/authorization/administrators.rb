module Authorization
  # Bootstrap and last-admin checks serialize on the same protected template.
  class Administrators
    def self.template
      Role.active.platform.find_by!(code: 'super_admin', protected_role: true)
    end

    def self.members(role)
      assigned = PlatformMembershipRole.live.where(role_id: role.id)
      PlatformMembership.active.where(user_id: User.active.select(:id), id: assigned.select(:platform_membership_id))
    end

    def self.includes_user?(user_id)
      role = Role.active.platform.find_by(code: 'super_admin', protected_role: true)
      role.present? && members(role).exists?(user_id:)
    end

    def self.last?(membership_id)
      role = Role.platform.lock.find_by(code: 'super_admin')
      return false unless role

      entries = members(role)
      entries.exists?(membership_id) && !entries.where.not(id: membership_id).exists?
    end
  end
end
