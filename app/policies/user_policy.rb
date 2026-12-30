# A verified identity permits administration of that account only.
class UserPolicy
  def initialize(actor, account)
    @actor = actor
    @account = account
  end

  def manage?
    @actor.is_a?(User) && @actor == @account && @actor.active? && @actor.kept?
  end
end
