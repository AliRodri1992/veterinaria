# Resume a verified personal session before resolving a workspace.
class IdentityController < ApplicationController
  skip_before_action :require_membership
  before_action :no_store, :authenticate_identity

  private

  def authenticate_identity
    identity = Authentication::Sessions.resume(cookies.encrypted[:identity])
    return redirect_to login_path unless identity

    Current.session = identity

    @pundit_user = identity.user
    authorize current_user, :manage?
  end

  delegate :user, to: :Current, prefix: :current
end
