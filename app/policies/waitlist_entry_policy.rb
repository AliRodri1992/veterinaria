# This permission exists only in an active platform workspace.
class WaitlistEntryPolicy < ApplicationPolicy
  def index?
    user.allowed?('waitlist.manage')
  end

  alias show? index?
  alias update? index?
  alias export? index?

  # No clinic or guardian can enumerate commercial contacts.
  class Scope < ApplicationPolicy::Scope
    def resolve
      user.allowed?('waitlist.manage') ? scope.all : scope.none
    end
  end
end
