# Populated only from a verified server-side membership by the identity layer.
class Current < ActiveSupport::CurrentAttributes
  attribute :access, :session, :company_membership, :branch_membership, :guardian, :platform_membership

  delegate :user, :current_portal, :current_company, :current_branch, to: :session, allow_nil: true
  alias portal current_portal
  alias company current_company
  alias branch current_branch

  def authorization
    Authorization::Context.new(session)
  end

  def load_clinic
    self.branch_membership = session.directory.assignments.find_by!(branch_id: branch.id)
    self.company_membership = branch_membership.company_membership
  end

  def load_workspace
    identity_id = session.user_id
    case portal
    when 'app'
      load_clinic
    when 'admin'
      self.platform_membership = PlatformMembership.active.find_by!(user_id: identity_id)
    when 'portal'
      self.guardian = Guardian.active.find_by!(user_id: identity_id)
    end
  end
end
